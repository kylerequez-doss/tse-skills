---
name: tse
description: Open a Pylon support ticket as its own herdr workspace — resolve which Customer-Installs org the ticket belongs to, make the ticket's working folder, and create a herdr workspace named "<Install> #<ticket>" with a "doss cli" tab (in the org's fds-configbases configbase) and a "robopmo" tab (in the ticket folder), each running a Claude session. Baton model: the doss tab always triages first (is this a V2 workflow issue or not?), the owning tab gathers context read-only, and then the only thing it may do is hand off to the other tab or to the user. One tab works at a time. Use when the user says "look at this ticket", "open this ticket", "let's work this Pylon", or pastes a Pylon issue URL (app.usepylon.com/issues?issueNumber=...) or a ticket number, especially from their main herdr workspace.
---

# Pylon ticket → herdr workspace

Turns "I want us to look at this ticket: <pylon url>" into a ready workspace with two
coordinating Claude sessions. **This session only sets up.** Triage, context, testing and
deploying happen in the two tabs under `references/two-tab-protocol.md`.

## Locations

- Customer installs (robopmo org folders): `~/Documents/ROBOPMO-Workspace/Customer-Installs/<Install>/`
- Configbases (doss CLI, git repo): `~/fds-configbases/{prod,staging}/<org-slug>/`
- Install ↔ configbase link: `doss-instance-json/org.json` `id` == `doss.json` `organizationId`
- Known Pylon account → install mappings: `references/install-map.md` (read it first)

## Steps

1. **Check herdr.** `test "${HERDR_ENV:-}" = 1`. If it fails, say you are not inside herdr and stop.

2. **Get the ticket number** from the URL: `issueNumber=<N>` in
   `https://app.usepylon.com/issues?issueNumber=<N>`. A bare `#N` or `N` works too. If the URL
   only carries a conversation/issue UUID, look the issue up with the Pylon MCP (`get_issue`)
   to get its number.

3. **Read the ticket** with the Pylon MCP (load via ToolSearch `select:mcp__claude_ai_Pylon__get_issue`
   if needed): `get_issue` for the number → title, account name, state, requester. Read only.

4. **Resolve the install folder** (exact folder name under Customer-Installs):
   - Check `references/install-map.md` for the Pylon account name.
   - Otherwise match the account name against `ls ~/Documents/ROBOPMO-Workspace/Customer-Installs`.
   - **One customer can have several installs** (e.g. `Mezcla` and `Mezcla v2.0 (1.5 OMS-IMS)`).
     If more than one folder matches, or none does, ask the user with AskUserQuestion — the
     ticket text often names the version/org; mention what you saw. After the user picks, add the
     mapping to `references/install-map.md` so it is not asked again.
   - If the customer has no install folder at all, stop and tell the user to run
     `robopmo get-org` for it (do not run it yourself).

5. **Pick a short topic slug** (2–4 words, kebab-case) from the ticket title, e.g. `so5199-shipping`.

6. **Run the setup script:**
   ```bash
   ~/.claude/skills/tse/scripts/open-ticket-workspace.sh \
     --install "<Install folder>" --ticket <N> --topic "<slug>"
   ```
   Add `--focus` only if the user asked to jump into the workspace. Add `--no-agents` only if
   the user wants plain shells, or `--no-start` if they want the doss tab to wait instead of
   triaging right away. The script is idempotent:
   it reuses an existing folder for the same ticket (any `pylon-N` / `pylon_N` / `ticket-N`
   naming) and an existing workspace with the same label instead of making duplicates.

7. **Check the agents came up**: the script's JSON has `cwd_ok` per tab and `agents.status`
   (`ready …` / `blocked at startup …` / `failed …` / `skipped …`) and `agents.triage`. If one is blocked, `herdr agent read <name>
   --source visible` shows why (usually a folder-trust prompt): tell the user which tab needs a
   keypress. Do not answer trust prompts for them.

   **Do not prompt either agent from this session** beyond what the script did (one triage
   prompt to the doss tab). The tabs fill in COORDINATION.md themselves.

8. **Report back** (raw URLs, per the user's WSL rule):
   - Workspace label and id, and the two tabs with their folders
   - Org slug, org id, V1 or V2 (V1 → fixes go through robopmo JSON verbs; V2 → configbase code
     through doss)
   - Pylon URL and admin URL on their own lines
   - If there is no configbase, say the `doss cli` tab opened in the ticket folder instead
     (`doss api ... --org <org-id>` still works there).
   - Agents: the doss tab is triaging, and the robopmo tab is idle until handed off to. After
     context, the owning tab hands off or stops for the user. Writes and deploys need the user's
     explicit approval, given in the tab that owns the change.

## What the script creates

| Thing | Value |
|---|---|
| Workspace label | `<Install> #<N>` (e.g. `Ark Foods #24468`) |
| Tab `doss cli` | cwd = `~/fds-configbases/<env>/<slug>/` (direnv picks prod/staging) |
| Tab `robopmo` | cwd = `Customer-Installs/<Install>/working_folders/pylon-<N>_<date>_<slug>/` |
| `TICKET.md` | org id, slug, V1/V2, configbase path, links, notes, and the **command playbook** |
| `COORDINATION.md` | phase, capabilities, open questions, plan (owner / test / deploy / verified by), approvals, message log |
| Agent `doss-<N>` (tab 1) | role from `<ticket>/.tse/doss-<N>.md` (system prompt); prompted to triage |
| Agent `robo-<N>` (tab 2) | role from `<ticket>/.tse/robo-<N>.md` (system prompt); idle until handed off to |

The user's fish config runs `cd ~` at shell startup, which overrides herdr's `--cwd`, so the
script waits for each tab's shell to be idle, `cd`s with a printed sentinel, checks the cwd, and
only then starts Claude (a fresh shell once swallowed the cd's Enter and glued `claude` onto it).

## How the two tabs work together (summary of `references/two-tab-protocol.md`)

- **Baton:** `COORDINATION.md` has a `Baton:` line. Only the named tab works on its own, and only
  on its current step. It starts at `doss-<N> · triage`.
- **1. Triage (doss tab, always first):** read the ticket, run `capabilities.sh`, and grep the
  configbase and mirror for the names the ticket mentions. Owner = **doss** if the problem sits in a
  V2 workflow, endpoint, or app; **robopmo** for everything else (JSON actions, tables, views, forms,
  rows, integrations, Radar, and any org without workflowsV2). Not the owner → hand off and stop.
- **2. Context (owner, read-only):** gather evidence and write Findings plus a proposed Plan with an
  owner per row. **Then stop.** The only allowed next move is a handoff to the other tab for its
  rows, or `Baton: user` with a summary and questions.
- **3+. Test, apply, deploy:** only when the user says so, in the tab that owns the row, with
  their words recorded in `## Approvals`.
- **Handoff:** log a `HANDOFF` entry → set `Baton:` → `herdr agent prompt <other> "[from <me>]
  HANDOFF L<k> …"` **without `--wait`**. A ping that is not a handoff to the baton holder gets a
  one-line acknowledgement and nothing else.
- **The user overrides everything:** typing in a tab makes that tab act, baton or not.

### The command playbook in TICKET.md

Rendered from `references/ticket-template.md` with the org's id and paths filled in. Each row is
"when you need X → run this", grouped by tab and by situation: start here, an automation failed,
a record is wrong / who changed it, why does it behave this way (offline data-flow), fixing a
JSON action/table/form, fixing data, the doss tab, wrap-up (`/tse-rca`). Read vs WRITE commands
are labelled. JSON-action (V1) sections are always included, because V2 orgs still run hundreds of
JSON actions; the configbase rows (`doss pull`, `admin-api` run inspection, `trigger`, `deploy`)
appear only for V2 orgs. Orgs without a configbase get `--org <id>` on their `doss api` rows.
To change what every new ticket gets, edit the template. Existing TICKET.md files are never
overwritten.

After step 7, add **ticket-specific** example rows under `## Notes` when the ticket names concrete
things: e.g. the actual `robopmo query-table -t "Sales Orders" --filter "Name=SO-5199"`, or
`robopmo view-executions --action <the action the ticket is about>`. Get ids from the mirror's
`_index.json`, never invent them.

## Rules

- Never create a workspace without a resolved install; never guess between installs.
- Don't close or rename workspaces/tabs this skill did not create.
- Setup (this session) is read-only against DOSS and Pylon: no ticket replies, no status changes,
  no deploys.
- Agent names are `robo-<N>` / `doss-<N>` and must be unique: if a live agent already has the
  name (ticket already open), the script reports the existing workspace instead.
