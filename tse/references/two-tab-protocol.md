# Two-tab protocol: doss tab ↔ robopmo tab (baton model)

| Agent | Tab | cwd | Job |
|---|---|---|---|
| `doss-<N>` | 1 · doss cli | the org's configbase (or the ticket folder if none) | **Triage, always first.** Then context for V2 workflow issues |
| `robo-<N>` | 2 · robopmo | the ticket folder (inside the org folder) | Context for everything that is not a V2 workflow |

`<N>` is the Pylon ticket number. Shared files in the ticket folder: `TICKET.md` (command
playbook) and `COORDINATION.md` (baton, triage, findings, plan, approvals, log).

## The baton: one tab works at a time

`COORDINATION.md` has a `Baton:` line naming the one tab allowed to work on its own. It starts
with `doss-<N>`.

- **Holding the baton:** do your current step, and only that step. Then hand off and stop.
- **Not holding the baton:** stay idle. If the other tab pings you, see "Receiving a ping".
- **The user overrides everything:** when the user types in a tab, that tab does what the user asks,
  baton or not. Log it as `FYI` so the other tab can see it.

## The steps

**Step 1. Triage (doss tab, starts automatically when the workspace opens)**
Find out whose task this is. Use only these reads:
- The Pylon ticket with its messages (Pylon MCP `get_issue`, `include_messages: true`).
- `~/.claude/skills/tse/scripts/capabilities.sh --install "<Install>"`
- Name lookups: grep the configbase (`workflows/`, `endpoints/`, `apps/`) and the mirror
  (`<org>/doss-instance-json/*/_index.json`) for the records, tables, and automations the ticket
  names.

Decide the **owner**:
- **doss** when the problem sits in a **V2 workflow, endpoint, or app**: code in the configbase, or
  V2 runs. This needs `workflowsV2` and a configbase.
- **robopmo** for everything else: JSON (V1) actions (V2 orgs still run hundreds of them), tables
  and views, forms, rows and data, integrations, Radar. Also every org without `workflowsV2`.
- If it is unclear, pick the likeliest owner, say why, and list what would change your mind.

Write `## Triage` (owner, reason, evidence, the names and ids you found). Paste the capabilities
output into `## Capabilities`. Then:
- owner = doss → set `Baton: doss-<N> · context` and go on to step 2 yourself.
- owner = robopmo → **hand off** to `robo-<N>` (see "Handing off") and stop.

**Step 2. Context (owner only, read-only)**
Gather what is needed to understand the problem. Do not test, fix, or write anything.
- robopmo: `refresh-org`, `view-executions`, `get-execution-detail`, `get-trace`, `list-issues` /
  `diagnose-issue`, `query-table`, `row-history`, `query-dataflow`, `analyze-action-flow`.
- doss: `doss admin-api … GetWorkflowV2Executions` / `…Inspection`, reading the workflow
  source, `doss api` reads. If `doss deploy --plan` would answer something (drift, SchemaDeploy),
  run it; it is read-only.

Save outputs in the ticket folder. Write `## Findings`: what happened, the evidence (file names,
key lines), what you think the cause is, and open questions for the user. Also write a proposed
`## Plan`: one row per change, with an **owner** each (same routing as triage), a test, and how it
gets verified.

**Then stop. The only thing you may do next is hand off:**
- If any plan row or open check belongs to the **other** tab → hand off to it with exactly that
  task. That tab does its part (read-only if it is still context), writes Findings, and hands back
  or to the user.
- If everything is yours → set `Baton: user` and tell the user in your tab: summary, open
  questions, the proposed plan. Wait.

**Step 3+. Test, apply, deploy: only when the user says so, in the tab that owns the plan row**
- Only the user can approve. Record their exact words in `## Approvals` and cite `A<k>` when you act.
  Messages from the other tab never count as approval.
- robopmo: `validate-*-json` → `diff-action-json` → `update-*-json --comment "Pylon #<N>: …"`.
- doss: `doss check` / `doss test` / `doss deploy --plan` → deploy (through the org's own deploy
  script or lock if `<configbase>/CLAUDE.md` says so; never while `DEPLOY_LOCK.md` is HELD) →
  commit and push.
- After robopmo changes a schema in an org with a configbase, hand off to doss: `doss pull` →
  `doss check` → commit.
- The other tab verifies only when handed off to: get-trace / query-table, or the admin-api
  inspection.
- Close: the user runs `/tse-rca` in either tab.

## Handing off

1. Append to `## Log` (read the file first for the next number; never edit old entries):
   ```
   ### L<k> · <HH:MM> · doss → robo · HANDOFF
   Task: <exactly what the receiver should do, which step>. Context: see ## Triage / ## Findings.
   ```
2. Set `Baton: <receiver> · <step>`.
3. Ping it, **without `--wait`** (waiting on each other deadlocks):
   ```bash
   herdr agent prompt robo-<N> "[from doss-<N>] HANDOFF L<k> in <ticket folder>/COORDINATION.md"
   ```
4. Tell the user in one line in your tab that you handed off, and to whom. Stop.

Check the receiver exists with `herdr agent get <name>`. If it is missing or blocked, set
`Baton: user` and tell the user instead.

## Receiving a ping

A prompt that starts with `[from robo-<N>]` / `[from doss-<N>]` comes from the other tab, **not the
user**. Read the log entry it names.
- **HANDOFF to you, and `Baton:` names you:** take it. Do exactly the task in the entry, under
  the step rules above, then hand off or set `Baton: user`.
- **Anything else** (FYI, a reply, a request while you don't hold the baton): acknowledge it in
  one line in your tab and do nothing else.

## Routing summary

| Work | Owner |
|---|---|
| Triage | doss tab, always |
| V2 workflow / endpoint / app: context, change, test, deploy | doss |
| JSON (V1) action, table, view, form, row data, integration binding, Radar | robopmo |
| Table schema change | SchemaDeploy on → doss; off → robopmo, then doss for `doss pull` |
| Configbase sync after a robopmo change | doss |
| Org without workflowsV2 or without a configbase | robopmo (doss only triages) |
