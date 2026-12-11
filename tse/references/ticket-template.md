# {{LABEL}}

- Pylon: https://app.usepylon.com/issues?issueNumber={{TICKET}}
- Install folder: {{ORG_DIR}}
- Org: {{SLUG}} (`{{ORG_ID}}`)
- Admin: https://admin.doss.com/organization/{{ORG_ID}}
- Workflows: {{WF_LABEL}}
- Configbase: {{CONFIGBASE_OR_NONE}}
- Opened: {{TODAY}}

## Tabs
- `doss cli`: {{DOSS_CWD}}
- `robopmo`: {{TICKET_DIR}}

## Notes

<!-- Ticket summary goes here: title, account, requester, state, what the customer reports. -->

---

## Command playbook

Placeholders: `<action-id>`, `<table>`, `<row-id>`, `<execution-id>` come from the ticket, the
mirror (`doss-instance-json/<kind>/_index.json` or `_browse/`) or a previous command's output.
Save anything you pull into this folder with `-o <file>.json` / `--output` so the RCA can cite it.
**Read** commands are safe any time. **Write** commands change the live customer org: confirm first.

### Start here (robopmo tab)

| When | Command |
|---|---|
| First thing on any ticket: make the mirror current | `robopmo refresh-org` |
| Check sign-ins and workspace health | `robopmo doctor` |
| Find a table / action id by name | `grep -i "<name>" ../../doss-instance-json/tables/_index.json` (or `actions/`) |

### "X didn't happen / an automation failed" (robopmo tab)

| When | Command |
|---|---|
| Recent failed JSON-action runs across the org | `robopmo view-executions --status FAILED --since 7d -o failed_runs.json` |
| Runs of one action | `robopmo view-executions --action <action-id> --since 7d` |
| One run step by step, with inputs/outputs and the error | `robopmo get-execution-detail <execution-id or job-id> -o exec_<id>.json` |
| Everything a run belongs to (v1 + v2 chain that fired it) | `robopmo get-trace <execution-id / job-id / row event id>` |
| DOSS-grouped failures (Radar) | `robopmo list-issues --since 7d` · `robopmo list-issues --search "<text>"` |
| One Radar issue's history | `robopmo get-issue <issue-id>` |
| Follow a Radar issue to the failing event and its trace | `robopmo diagnose-issue <issue-id>` |
| One system event (who/what ran) | `robopmo get-system-event <event-id>` |

### "This record is wrong / who changed it" (robopmo tab)

| When | Command |
|---|---|
| Look up a record by a column value | `robopmo query-table -t "<Table Name>" --filter "Name=SO-5199" -o rows.json` |
| Partial match / comparisons | `--filter "Name~5199"` · `--filter "Quantity>0"` (repeatable) |
| Who changed which cell, when | `robopmo row-history <row-id> --all` · one column: `--column "<Column>"` |
| Whole table to CSV for analysis | `robopmo download-table -t "<Table Name>" --output <table>.csv` |
| Record link to send the user | `https://app.doss.com/record/<row-id>` |

### "Why does it behave this way" — offline, from the mirror (robopmo tab)

| When | Command |
|---|---|
| What fires when a table changes | `robopmo query-dataflow triggered-by <table_slug>` |
| What writes to a column | `robopmo query-dataflow writes-to <table_slug>.<col_slug>` |
| Where a column's value comes from | `robopmo query-dataflow column-lineage <table_slug>.<col_slug>` |
| What a change could break | `robopmo query-dataflow blast-radius <table_slug>` |
| Every step of one action and where each value comes from | `robopmo analyze-action-flow <action-id>` (`--format mermaid` for a diagram) |
| Which integration connection a step uses (Shopify, QBO, 3PL…) | `robopmo wire-action-step <action-id>` · all connections: `robopmo list-integrations` |

### Fixing a JSON (V1) action / table / form (robopmo tab) — WRITE

V2 orgs still run hundreds of JSON actions alongside their configbase; this applies to those too.

| When | Command |
|---|---|
| Snapshot before editing | `cp ../../doss-instance-json/actions/<action-id>.json ./<action-id>_BEFORE.json && cp ./<action-id>_BEFORE.json ./<action-id>_AFTER.json` |
| Check the edit with DOSS (nothing saved) | `robopmo validate-action-json <action-id>_AFTER.json` |
| Review the change | `robopmo diff-action-json <action-id>_BEFORE.json <action-id>_AFTER.json` |
| Ship it | `robopmo update-action-json <action-id>_AFTER.json <action-id> --comment "Pylon #{{TICKET}}: <why>"` |
| Turn an action off | `robopmo deactivate-action <action-id>` |
| Re-run it with sample data (preview, then run) | `robopmo test-action <action-id> --dry-run` → `robopmo test-action <action-id> --yes` |
| Rebind an integration step | `robopmo wire-action-step <action-id> <step-slug> --integration <integration-id>` |
| Table / form schema | `validate-table-json` → `update-table-json` (drops omitted columns unless `--allow-column-deletes`) · `validate-formv2-json` → `update-formv2-json` |

### Fixing data (robopmo tab) — WRITE

| When | Command |
|---|---|
| Change one cell | `robopmo update-table-row -t "<Table Name>" --row-id <row-id> --field "<Column>" --value "<value>"` |
| Add a row | `robopmo add-table-row <table-id> --values '{"Column": "value"}'` |
| Attach a file to a row | `robopmo upload-document <table-id> --row-id <row-id> --field "<File column>" --file <path>` |
| Re-submit a form as the user would | `robopmo submit-form <form-id> --values '{"Input label": "value"}'` |

### doss tab

{{DOSS_TAB_NOTE}}

| When | Command |
|---|---|
| Who am I signed in as, per org | `doss auth status` · sign in: `doss auth login --org {{ORG_ID}}` |
| Find a GraphQL operation | `doss api list --grep <Word>` (regex, case-sensitive) → `doss api describe <operation>` |
| Read an action's full JSON from the server | `doss api call actionJson --var actionId=<action-id>{{ORG_FLAG}}` |
| List tables with ids | `doss api call DrillDownTables{{ORG_FLAG}}` |
@@v2
| Sync the configbase with what's deployed | `doss pull` (Bootloader orgs: see the `bootloader-subtree` skill first) · then `doss check` |
| Recent V2 workflow runs (failed only) | `doss admin-api call GetWorkflowV2Executions --var organizationId={{ORG_ID}} --var limit=20 --var statusCode=Error` |
| Find a run by text in its payload/logs | `doss admin-api call GetWorkflowV2Executions --var organizationId={{ORG_ID}} --var search=<SO-5199>` |
| One V2 run in full (error stack with file:line, logs, every table call) | `doss admin-api call GetWorkflowV2ExecutionInspection --var organizationId={{ORG_ID}} --var executionId=<execution-id> > v2_exec_<id>.json` |
| Same run in the browser | `https://admin.doss.com/organization/{{ORG_ID}}/configbase/execution/<execution-id>` |
| Where the code lives | `ls workflows/ endpoints/ apps/` · `grep -rn "<table or field>" workflows/` |
| Re-fire a workflow on a record — WRITE | `doss trigger <workflow-id> --row <row-id>` (add `--trigger <slug>` if it has several) |
| Run the tests | `doss test` |
| Preview a deploy | `doss deploy --plan` (or `doss deploy workflow:<id> --plan`) |
| Deploy — WRITE, prod, needs explicit OK | `doss deploy workflow:<id>` then commit + push the configbase |
@@end

### Wrap-up

| When | Command |
|---|---|
| Write the RCA (Initial / Follow-up / Close the Loop) | `/tse-rca` in Claude, from this folder |
