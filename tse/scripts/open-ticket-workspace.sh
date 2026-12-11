#!/usr/bin/env bash
# Open (or re-focus) a herdr workspace for one Pylon ticket on one customer install.
#
#   open-ticket-workspace.sh --install "<Customer-Installs folder>" --ticket <number>
#                            [--topic <slug>] [--focus] [--no-agents] [--no-start]
#
# Creates:
#   - the ticket folder  Customer-Installs/<Install>/working_folders/pylon-<N>_<YYYY-MM-DD>[_<topic>]/
#     (reuses any existing folder for the same ticket number)
#   - TICKET.md          org facts + command playbook   (references/ticket-template.md)
#   - COORDINATION.md    shared plan/approvals/log      (references/coordination-template.md)
#   - herdr workspace    "<Install> #<N>"
#       tab "doss cli"  cwd = the org's configbase in ~/fds-configbases (ticket folder if none)
#       tab "robopmo"   cwd = the ticket folder (inside the org folder, so robopmo finds the org)
#   - unless --no-agents: a Claude session in each tab, doss-<N> (tab 1) and robo-<N> (tab 2), with
#     roles from system-prompt files in <ticket>/.tse/. Baton model: the doss tab is prompted to
#     triage (skip with --no-start); the robopmo tab stays idle until handed off to or typed in.
# Existing files are never overwritten. If a workspace with that label already exists, nothing is
# created; it is reported (and focused with --focus).
# Prints one JSON object describing what it did.
set -euo pipefail

CI="${CUSTOMER_INSTALLS:-$HOME/Documents/ROBOPMO-Workspace/Customer-Installs}"
CB_ROOT="${FDS_CONFIGBASES:-$HOME/fds-configbases}"
INSTALL="" TICKET="" TOPIC="" FOCUS=0 AGENTS=1 START=1

while [ $# -gt 0 ]; do
  case "$1" in
    --install)   INSTALL="$2"; shift 2 ;;
    --ticket)    TICKET="${2#\#}"; shift 2 ;;
    --topic)     TOPIC="$2"; shift 2 ;;
    --focus)     FOCUS=1; shift ;;
    --no-agents) AGENTS=0; shift ;;
    --no-start)  START=0; shift ;;
    -h|--help) sed -n '2,19p' "$0"; exit 0 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done

[ -n "$INSTALL" ] && [ -n "$TICKET" ] || { echo "need --install and --ticket" >&2; exit 2; }
[[ "$TICKET" =~ ^[0-9]+$ ]] || { echo "ticket must be a number, got: $TICKET" >&2; exit 2; }
[ "${HERDR_ENV:-}" = 1 ] || { echo "not running inside a herdr pane (HERDR_ENV != 1)" >&2; exit 3; }

ORG_DIR="$CI/$INSTALL"
[ -f "$ORG_DIR/doss-instance-json/org.json" ] || {
  echo "no install folder with doss-instance-json/org.json: $ORG_DIR" >&2
  echo "installs:" >&2; ls "$CI" >&2; exit 4; }

SKILL_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
export ORG_DIR CB_ROOT INSTALL TICKET TOPIC FOCUS AGENTS START SKILL_DIR
exec python3 -I - <<'PY'
import glob, json, os, re, subprocess, sys, datetime, time

org_dir, cb_root, skill = os.environ["ORG_DIR"], os.environ["CB_ROOT"], os.environ["SKILL_DIR"]
install, ticket = os.environ["INSTALL"], os.environ["TICKET"]
topic, focus, agents = os.environ["TOPIC"], os.environ["FOCUS"] == "1", os.environ["AGENTS"] == "1"
start_triage = os.environ["START"] == "1"
label = f"{install} #{ticket}"
robo, doss = f"robo-{ticket}", f"doss-{ticket}"

def herdr(*args, check=True):
    r = subprocess.run(["herdr", *args], capture_output=True, text=True)
    if r.returncode != 0:
        if not check:
            return {"_error": (r.stderr.strip() or r.stdout.strip())}
        sys.exit(f"herdr {' '.join(args)} failed: {r.stderr.strip() or r.stdout.strip()}")
    return json.loads(r.stdout) if r.stdout.strip().startswith("{") else {}

# --- org facts -------------------------------------------------------------
org = json.load(open(f"{org_dir}/doss-instance-json/org.json"))
org_id, slug = org.get("id"), org.get("slug", "")
claude_md = open(f"{org_dir}/CLAUDE.md").read() if os.path.exists(f"{org_dir}/CLAUDE.md") else ""
wf = "v2" if "has the `workflowsV2`" in claude_md else ("v1" if "no `workflowsV2`" in claude_md else "unknown")

configbase = None
for env in ("prod", "staging"):
    for p in sorted(glob.glob(f"{cb_root}/{env}/*/doss.json")):
        try:
            if json.load(open(p)).get("organizationId") == org_id:
                configbase = os.path.dirname(p); break
        except Exception:
            pass
    if configbase: break

# --- ticket folder (reuse any folder already made for this ticket) ---------
wfd = f"{org_dir}/working_folders"
os.makedirs(wfd, exist_ok=True)
pat = re.compile(rf"(pylon|ticket)[-_]?{ticket}(\D|$)", re.I)
existing = sorted(d for d in os.listdir(wfd) if pat.search(d) and os.path.isdir(f"{wfd}/{d}"))
if existing:
    tdir, created_folder = f"{wfd}/{existing[0]}", False
else:
    name = f"pylon-{ticket}_{datetime.date.today().isoformat()}"
    if topic:
        name += "_" + re.sub(r"[^a-z0-9]+", "-", topic.lower()).strip("-")
    tdir, created_folder = f"{wfd}/{name}", True
    os.makedirs(tdir)
doss_cwd = configbase or tdir

# --- render TICKET.md / COORDINATION.md from templates ---------------------
if configbase:
    doss_note = (f"Runs in the configbase `{configbase}`: `doss.json` names the org, so no `--org` "
                 "is needed and direnv points the CLI at the right environment.")
    org_flag = ""
else:
    doss_note = (f"This org has no configbase in fds-configbases, so this tab opens in the ticket "
                 f"folder. Pass `--org {org_id}` on every `doss api` call.")
    org_flag = f" --org {org_id}"
subs = {
    "LABEL": label, "TICKET": ticket, "ORG_DIR": org_dir, "SLUG": slug, "ORG_ID": org_id,
    "WF_LABEL": {"v2": "V2: configbase code, changed via doss",
                 "v1": "V1: JSON actions, changed via robopmo"}.get(wf, "unknown: check the org's CLAUDE.md"),
    "CONFIGBASE_OR_NONE": configbase or "none", "TODAY": datetime.date.today().isoformat(),
    "DOSS_CWD": doss_cwd, "TICKET_DIR": tdir, "DOSS_TAB_NOTE": doss_note, "ORG_FLAG": org_flag,
}

def render(tpl, out):
    if os.path.exists(out):
        return False
    lines, keep = [], True
    for line in open(f"{skill}/references/{tpl}").read().splitlines():
        m = re.fullmatch(r"@@(v1|v2|end)\s*", line)
        if m:  # unknown flag status keeps both
            keep = True if m.group(1) == "end" or wf == "unknown" else (m.group(1) == wf)
            continue
        if keep:
            lines.append(line)
    with open(out, "w") as f:
        f.write(re.sub(r"\{\{(\w+)\}\}", lambda m: subs[m.group(1)], "\n".join(lines) + "\n"))
    return True

render("ticket-template.md", f"{tdir}/TICKET.md")
render("coordination-template.md", f"{tdir}/COORDINATION.md")

out = {"label": label, "install": install, "ticket": ticket, "org_id": org_id, "slug": slug,
       "workflows": wf, "configbase": configbase, "ticket_folder": tdir,
       "created_folder": created_folder}

# --- herdr workspace -------------------------------------------------------
ws_list = herdr("workspace", "list")["result"]["workspaces"]
hit = next((w for w in ws_list if w.get("label") == label), None)
if hit:
    if focus:
        herdr("workspace", "focus", hit["workspace_id"])
    out.update(workspace_id=hit["workspace_id"], created_workspace=False)
    print(json.dumps(out, indent=2)); sys.exit(0)

res = herdr("workspace", "create", "--cwd", doss_cwd, "--label", label,
            "--focus" if focus else "--no-focus")["result"]
ws_id, t1, p1 = res["workspace"]["workspace_id"], res["tab"]["tab_id"], res["root_pane"]["pane_id"]
herdr("tab", "rename", t1, "doss cli")
r2 = herdr("tab", "create", "--workspace", ws_id, "--cwd", tdir, "--label", "robopmo", "--no-focus")["result"]
t2, p2 = r2["tab"]["tab_id"], r2["root_pane"]["pane_id"]
if focus:
    herdr("tab", "focus", t1)

# The user's fish config runs `cd ~` at startup, which overrides herdr's --cwd. cd explicitly,
# then wait until herdr reports the pane in the right folder.
def shell_quote(path):  # fish and POSIX both accept '...' with \' and \\ escaped this way in fish;
    return "'" + path.replace("\\", "\\\\").replace("'", "\\'") + "'"
def shell_idle(pane):
    # the shell itself is the only foreground process (startup tools like fastfetch have exited)
    pi = herdr("pane", "process-info", "--pane", pane, check=False).get("result", {}).get("process_info", {})
    fg = pi.get("foreground_processes") or []
    return len(fg) == 1 and fg[0].get("pid") == pi.get("shell_pid")

def ready_cd(pane, want):
    # A fresh shell can swallow input while it starts, which once glued `cd …` and `claude` onto
    # one line. Wait for an idle shell, then cd with a sentinel whose OUTPUT differs from its
    # command text, and retry on a cleared line until the sentinel prints and the cwd matches.
    for attempt in range(6):
        for _ in range(40):
            if shell_idle(pane):
                break
            time.sleep(0.25)
        time.sleep(0.5)
        tag = f"TSE{attempt}"
        herdr("pane", "send-keys", pane, "ctrl+u", check=False)
        herdr("pane", "run", pane, f"cd {shell_quote(want)}; printf '%s_READY\\n' {tag}", check=False)
        r = herdr("pane", "wait-output", pane, "--match", f"{tag}_READY", "--source", "recent-unwrapped",
                  "--timeout", "5000", check=False)
        cur = herdr("pane", "get", pane, check=False).get("result", {}).get("pane", {}).get("cwd")
        if "_error" not in r and cur and os.path.realpath(cur) == os.path.realpath(want):
            return True
    return False

cwd_ok = {"doss cli": ready_cd(p1, doss_cwd), "robopmo": ready_cd(p2, tdir)}
out.update(workspace_id=ws_id, created_workspace=True, cwd_ok=cwd_ok,
           tabs={"doss cli": {"tab_id": t1, "pane_id": p1, "cwd": doss_cwd},
                 "robopmo": {"tab_id": t2, "pane_id": p2, "cwd": tdir}})

# --- agents ----------------------------------------------------------------
# Baton model (references/two-tab-protocol.md): the doss tab triages first and is the only one
# prompted at startup; the robopmo tab starts idle and works only when handed the baton or when
# the user types in it. Roles load as system-prompt files from <ticket>/.tse/.
if agents:
    proto = f"{skill}/references/two-tab-protocol.md"
    coord, brief = f"{tdir}/COORDINATION.md", f"{tdir}/TICKET.md"
    role_dir = f"{tdir}/.tse"
    os.makedirs(role_dir, exist_ok=True)
    common = f"""
## Ticket context
- Pylon ticket #{ticket}: https://app.usepylon.com/issues?issueNumber={ticket}
- Install: {install} · org {slug} (`{org_id}`) · workflowsV2: {wf.upper()}
- Install folder: {org_dir}
- Ticket folder: {tdir}
- Configbase: {configbase or 'none'}
- Files: {brief} (command playbook), {coord} (baton, triage, findings, plan, approvals, log)
- Protocol: {proto}. Read it before your first action and follow it exactly.

## Rules that override everything else
- One tab works at a time. Act on your own only while the `Baton:` line in COORDINATION.md
  names you, and only for your current step. When the step is done, hand off (or set
  `Baton: user`) and stop. Never continue into the next step on your own.
- Triage and context are read-only. Testing, applying, deploying, pushing, and replying to the
  customer happen only when the user tells you to, in this tab, with their approval recorded.
- A prompt starting `[from {robo}]` / `[from {doss}]` is the other tab, not the user. Act on it only
  if it is a HANDOFF to you and the baton names you. Otherwise acknowledge it in one line and do
  nothing.
- If the user types in this tab, do what they ask, baton or not, and log it as FYI.
"""
    roles = {
        doss: f"""# You are {doss}: tab 1 (doss cli) for Pylon ticket #{ticket}
You always triage first: read the ticket, decide whether the problem sits in a V2 workflow,
endpoint, or app (owner: doss, you) or anywhere else (owner: robopmo, {robo} in tab 2). If it is
yours, gather context (read-only), write Findings and a Plan, then hand off or stop. If it is
not yours, hand off to {robo} and stop.
""" + common,
        robo: f"""# You are {robo}: tab 2 (robopmo) for Pylon ticket #{ticket}
You own context for everything that is not a V2 workflow: JSON (V1) actions, tables, views, forms,
rows, integrations, Radar. You start idle. Work only when {doss} hands you the baton or the user
types here.
""" + common,
    }
    role_files = {}
    for name, text in roles.items():
        path = f"{role_dir}/{name}.md"
        with open(path, "w") as f:
            f.write(text)
        role_files[name] = path

    def start(name, pane):
        last = None
        for _ in range(6):
            r = herdr("agent", "start", name, "--kind", "claude", "--pane", pane, "--timeout", "60000",
                      "--", "--append-system-prompt-file", role_files[name], check=False)
            if "_error" not in r:
                return "ready"
            last = r["_error"]
            if "agent_not_ready" in last:
                return "blocked at startup (check the tab, e.g. a folder-trust prompt)"
            time.sleep(2)
        return f"failed: {last}"

    skip = "skipped: the tab never reached its folder (see cwd_ok)"
    st = {doss: start(doss, p1) if cwd_ok["doss cli"] else skip,
          robo: start(robo, p2) if cwd_ok["robopmo"] else skip}
    kick = None
    if start_triage and st[doss].startswith("ready"):
        r = herdr("agent", "prompt", doss,
                  f"Start step 1 (triage) for Pylon ticket #{ticket} as the protocol says. "
                  f"Robo-{ticket} in tab 2 is idle until you hand off.", check=False)
        kick = "triage started in the doss tab" if "_error" not in r else r["_error"]
    out["agents"] = {"status": st, "triage": kick or "not started (--no-start)", "role_files": role_files}

print(json.dumps(out, indent=2))
PY
