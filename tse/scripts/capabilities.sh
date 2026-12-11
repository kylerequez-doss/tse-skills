#!/usr/bin/env bash
# Who-does-what check for one install: which tool (robopmo / doss) can read, change, test and
# deploy each kind of thing in this org, from local facts plus both CLIs' sign-in state.
#
#   capabilities.sh --install "<Customer-Installs folder>" [--json]
#
# Read-only. Does not call `doss deploy --plan` (slow); SchemaDeploy is reported as "unknown"
# until the doss tab checks it, and the lead records the answer in COORDINATION.md.
set -euo pipefail
CI="${CUSTOMER_INSTALLS:-$HOME/Documents/ROBOPMO-Workspace/Customer-Installs}"
CB_ROOT="${FDS_CONFIGBASES:-$HOME/fds-configbases}"
INSTALL="" JSON=0
while [ $# -gt 0 ]; do
  case "$1" in
    --install) INSTALL="$2"; shift 2 ;;
    --json) JSON=1; shift ;;
    -h|--help) sed -n '2,8p' "$0"; exit 0 ;;
    *) echo "unknown argument: $1" >&2; exit 2 ;;
  esac
done
[ -n "$INSTALL" ] || { echo "need --install" >&2; exit 2; }
ORG_DIR="$CI/$INSTALL"
[ -f "$ORG_DIR/doss-instance-json/org.json" ] || { echo "not an install folder: $ORG_DIR" >&2; exit 4; }

DOSS_AUTH="$(doss auth status --json 2>/dev/null || echo '{}')"
ROBO_AUTH="$(robopmo auth status --json 2>/dev/null || echo '{}')"
export ORG_DIR CB_ROOT JSON DOSS_AUTH ROBO_AUTH
exec python3 -I - <<'PY'
import glob, json, os, subprocess, time

org_dir, cb_root = os.environ["ORG_DIR"], os.environ["CB_ROOT"]
org = json.load(open(f"{org_dir}/doss-instance-json/org.json"))
org_id, slug = org["id"], org.get("slug", "")
md = open(f"{org_dir}/CLAUDE.md").read() if os.path.exists(f"{org_dir}/CLAUDE.md") else ""
v2 = True if "has the `workflowsV2`" in md else (False if "no `workflowsV2`" in md else None)

def count(kind):
    try:
        d = json.load(open(f"{org_dir}/doss-instance-json/{kind}/_index.json"))
        return len(d.get("entries", d)) if isinstance(d, dict) else len(d)
    except Exception:
        return None

cb = None
for env in ("prod", "staging"):
    for p in sorted(glob.glob(f"{cb_root}/{env}/*/doss.json")):
        try:
            if json.load(open(p)).get("organizationId") == org_id:
                cb = os.path.dirname(p); break
        except Exception:
            pass
    if cb: break

def entries(d):
    if not os.path.isdir(d): return 0
    return len([e for e in os.listdir(d) if not e.startswith((".", "_", "index.")) and (e.endswith((".ts", ".tsx")) or os.path.isdir(f"{d}/{e}"))])

cb_info = {}
if cb:
    rel = os.path.relpath(cb, cb_root)
    git = lambda *a: subprocess.run(["git", "-C", cb_root, *a], capture_output=True, text=True).stdout.strip()
    cb_info = {
        "path": cb,
        "v2_workflows": entries(f"{cb}/workflows"),
        "endpoints": entries(f"{cb}/endpoints"),
        "apps": entries(f"{cb}/apps"),
        "deploy_lock": open(f"{cb}/DEPLOY_LOCK.md").read().strip().splitlines()[:2] if os.path.exists(f"{cb}/DEPLOY_LOCK.md") else None,
        "org_rules": f"{cb}/CLAUDE.md" if os.path.exists(f"{cb}/CLAUDE.md") else None,
        "bootloader_subtree": bool(git("log", "-1", f"--grep=^git-subtree-dir: {rel}", "--format=%h")),
        "uncommitted_changes": bool(git("status", "--porcelain", "--", rel)),
    }

now = time.time()
def doss_auth():
    try:
        for o in json.loads(os.environ["DOSS_AUTH"]).get("organizations", []):
            if o.get("organizationId") == org_id:
                return {"state": o.get("sessionState"), "expires": o.get("sessionExpiresAt")}
    except Exception:
        pass
    return None
def robo_auth():
    try:
        a = json.loads(os.environ["ROBO_AUTH"])
        app = next((x for x in a.get("apps", []) if x.get("orgId") == org_id), None)
        adm = a.get("admin", {})
        left = lambda e: None if not e else round((e - now) / 3600, 1)
        return {"admin_hours_left": left(adm.get("expiresAt")) if adm.get("present") else None,
                "app_hours_left": left(app.get("expiresAt")) if app else None}
    except Exception:
        return {}

da, ra = doss_auth(), robo_auth()
facts = {
    "install": os.path.basename(org_dir), "org_id": org_id, "slug": slug,
    "workflowsV2": v2, "json_actions": count("actions"), "tables": count("tables"),
    "forms_v2": count("forms"), "configbase": cb_info or None,
    "schema_deploy": "unknown (doss tab: `doss deploy --plan` — SCHEMA_DEPLOY_DISABLED means off)" if cb else "n/a",
    "auth": {"doss": da if da is not None else "see `doss auth status`", "robopmo": ra},
}

R, D, B, X = "robopmo", "doss", "both", "—"
has_cb = bool(cb)
routes = [
    ("JSON (V1) action: read / trace runs", R, "view-executions, get-execution-detail, get-trace"),
    ("JSON (V1) action: change", R, "validate → diff → update-action-json; never via doss"),
    ("JSON (V1) action: test", R, "test-action --dry-run → --yes"),
    ("V2 workflow / endpoint / app: read runs", D if v2 else X, "doss admin-api GetWorkflowV2Executions / ...Inspection; robopmo get-trace for the cross-chain"),
    ("V2 workflow / endpoint / app: change + test", D if (v2 and has_cb) else X, "configbase-write → doss check → doss test → doss trigger"),
    ("V2 deploy", D if (v2 and has_cb) else X, "doss deploy --plan → explicit user OK → deploy → commit + push"),
    ("Table schema change", "SchemaDeploy on: doss · off: robopmo (then doss pull)" if has_cb else R,
     "flag on: edit business-objects/ + deploy; flag off: update-table-json / UI, then doss tab runs doss pull + commit"),
    ("FormV2 change", R, "validate-formv2-json → update-formv2-json"),
    ("Row data: read", B, "robopmo query-table / row-history (preferred); doss api getTableRows"),
    ("Row data: fix", R, "update-table-row / add-table-row (doss api updateTableCell as fallback)"),
    ("Radar issues", R, "list-issues, diagnose-issue"),
    ("Integration bindings", R, "list-integrations, wire-action-step"),
    ("Keep configbase in sync after any robopmo change", D if has_cb else X, "doss pull → doss check → commit"),
]

if os.environ["JSON"] == "1":
    print(json.dumps({"facts": facts, "routes": [dict(zip(("work", "owner", "how"), r)) for r in routes]}, indent=2))
else:
    print(f"## Capabilities: {facts['install']} (`{org_id}`)\n")
    print(f"- workflowsV2: {v2} · JSON actions: {facts['json_actions']} · tables: {facts['tables']} · forms: {facts['forms_v2']}")
    if cb_info:
        print(f"- configbase: {cb} · V2 workflows {cb_info['v2_workflows']}, endpoints {cb_info['endpoints']}, apps {cb_info['apps']}"
              f" · bootloader subtree: {cb_info['bootloader_subtree']} · uncommitted: {cb_info['uncommitted_changes']}")
        if cb_info["org_rules"]:
            print(f"- **Org-specific rules: {cb_info['org_rules']} — read before testing or deploying** (may mandate a deploy script / lock)")
        if cb_info["deploy_lock"]:
            lk = cb_info["deploy_lock"]
            state = "FREE" if lk[0].strip().upper() == "FREE" else "HELD — do not deploy; tell the user"
            print(f"- DEPLOY_LOCK.md: {state} · {' / '.join(lk)}  (never edit it by hand)")
    else:
        print("- configbase: none → doss is read-only here (`doss api ... --org <id>`)")
    print(f"- SchemaDeploy: {facts['schema_deploy']}")
    def hrs(h): return "none" if h is None else (f"{h}h left" if h > 0 else f"expired {-h}h ago")
    print(f"- robopmo sign-in: admin {hrs(ra.get('admin_hours_left'))}, org app {hrs(ra.get('app_hours_left'))}"
          " (access-token expiry; robopmo may refresh it, a refused call means `robopmo auth doss-admin` / `auth doss-app`)")
    print(f"- doss sign-in: {(da['state'] + ', expires ' + str(da['expires'])) if da else 'none for this org → `doss auth login --org ' + org_id + '`'}\n")
    print("| Work | Owner | How |\n|---|---|---|")
    for w, o, h in routes:
        print(f"| {w} | {o} | {h} |")
PY
