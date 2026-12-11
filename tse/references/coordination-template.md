# Coordination: {{LABEL}}

Baton: doss-{{TICKET}} · triage

- Tab 1 `doss-{{TICKET}}` (doss cli, {{DOSS_CWD}}): triage first, then V2 workflow context
- Tab 2 `robo-{{TICKET}}` (robopmo, {{TICKET_DIR}}): context for everything else
- Protocol: ~/.claude/skills/tse/references/two-tab-protocol.md
- Hand off: log `HANDOFF` → set `Baton:` → `herdr agent prompt <other> "[from <me>] HANDOFF L<k> in {{TICKET_DIR}}/COORDINATION.md"` (never `--wait`)

## Triage
<!-- doss tab: owner (doss | robopmo), reason, evidence, names/ids found -->

## Capabilities
<!-- capabilities.sh output -->

## Findings
<!-- owner: what happened, evidence (files in this folder, key lines), likely cause -->

## Open questions
<!-- Q<k> · question · answer (from the user) -->

## Plan
| # | Change | Owner | Test | Apply / deploy | Verified by | WRITE | Status |
|---|---|---|---|---|---|---|---|

## Approvals
<!-- A<k> · time · "user's exact words" · covers: plan rows. Only the user approves. -->

## Log
