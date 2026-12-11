---
name: tse-rca
description: Draft an internal TSE RCA (Initial, Follow-up, or Close the Loop) for a post-go-live DOSS customer ticket from the investigation already done in this session, in the team's Pylon RCA format, with continuity across earlier RCAs for the same ticket. Use when the user says /tse-rca, "write the RCA", "initial RCA", "follow-up RCA", "close the loop RCA", or asks to write up a Pylon ticket investigation.
---

# TSE RCA

Write a clear, technically precise internal RCA from the ticket context already in the session. Explain the issue, the business context, the evidence, and the fix (proposed or completed) concisely, without dropping anything another TSE teammate needs to judge the findings or pick up the work.

## Keep it short (always)

The user wants every RCA short and concise by default, not only when asked. A teammate should read it in under a minute.

- **Related Table / Record:** one line of comma-separated links. No sub-bullets, no labels per link.
- **What was happening:** 2-3 sentences. The symptom, which records, and the impact.
- **What we found:** 3-6 bullets, one line each where possible. Lead with the cause. Include the short error text only when it is the evidence. Put open questions in one "Not yet confirmed:" bullet with short sub-items.
- **Proposed Fix / Resolution:** at most 3 numbered steps, plus one verify line. Rejected alternatives get one line at most.
- **Cut:** background explanation of how the platform works, repeated restatements of the same fact, full filter expressions or payloads (keep one short excerpt only if it is the proof), and any side findings that don't change the fix.
- Being short never removes required links, IDs, dates or the "Not yet confirmed" items. Shorten the wording, not the evidence.

## Scope and inputs

- **Stage:** take Initial, Follow-up, or Close the Loop from the request. If the stage or the ticket is unclear, ask. Never mix tickets.
- **Evidence:** use what the session already has: the user's clarifications, `robopmo` output (`get-execution-detail`, `get-trace`, `query-table`, `row-history` …), the org mirror, integration evidence, and earlier RCA entries.
- **Do not investigate further.** Don't rerun actions, change DOSS data or config, or post anything to Pylon. Return a draft for the user to review and paste themselves. The one exception is the read-only lookups that resolve record links (see "Link every DOSS record").
- **Earlier entries:** a Follow-up or Close the Loop needs the earlier RCA(s) for this ticket. Look in the session first, then in the ticket's working folder (`Customer-Installs/<Org>/working_folders/*<ticket#>*/RCA_*.md`). If you can't find them, ask for them. Never claim you checked continuity against an entry you haven't read.
- **Missing information:** if essential information can't be found in context, ask for all of it in one message.

## Link every DOSS record

Every time the RCA names something that lives in DOSS, the name is a link, everywhere it appears: the reference fields, the narrative and the bullets. That covers records such as `SO-12313`, PO, TO, FR, SHIP-IN, LOC and RQC numbers, and the tables, forms, actions, action steps and workspaces they belong to.

- **Format:** `[SO-12313](https://app.doss.com/record/<row_uuid>)`. Use the canonical patterns in references/output-patterns.md. A record always links to `app.doss.com/record/<row_uuid>`.
- **Finding the row UUID**, in this order:
  1. Take it from the session evidence: execution payloads, `query-table` output, earlier RCAs, Pylon messages.
  2. If it isn't there, look it up read-only. Find the table in `doss-instance-json/tables/_index.json`, then run `robopmo query-table <table-id> --filter "<ID column>=SO-12313" --limit 2` from the org folder and take the row's `id`.
  3. Use a link only when exactly one row matches. If there are zero or several matches, don't guess a link.
- **Can't resolve it?** Don't invent an ID and don't leave the record unlinked without saying so. Before you return the draft, list the records you couldn't link and ask the user for the IDs or links. Never deliver a draft with a silently missing link.
- **Executions:** every cited run is linked as well. The pattern is under "Link to Job Execution" in references/output-patterns.md and is built from `robopmo get-execution-detail <inv_id> --json` (a read-only lookup, allowed).
- **External objects:** Extensiv IDs, QuickBooks documents, emails and other non-DOSS objects are not linked, unless the session holds a real URL for them.

## Classification fields

- **Carry forward** Priority, Question Type, and Module from the earlier RCA for the same ticket.
- **First RCA:** use the values the user gave.
- **Never** infer these fields or quietly reclassify a ticket. Change one only when the user asks, and explain the change in the narrative if it matters for continuity.
- **If a value is missing,** ask the user to pick from these exact values:
  - **Priority:** P0; P1; P2. Pylon's priority field maps directly: Critical = P0, High = P1, Medium = P2. When the ticket's Pylon priority is set, use the mapped value without asking.
  - **Question Type:** Workflow Issue; User Error / Training; Platform Issue; Engineering Issue; Integration Partner Issue; Data Entry; Feature Request - Instance; Feature Request - Platform; General Inquiry.
  - **Module:** FinAcc; Order Management; Procurement; Inventory Management; Freight & Fulfillment; Dashboards and Reports; Platform.

## Evidence and continuity

- **Only supported facts.** Include only relevant facts the evidence supports. Don't fill gaps with plausible explanations, guessed impact, or invented results. If the customer reported something that hasn't been verified, say it was reported.
- **Root cause needs proof.** A confirmed error is not proof of the root cause. State a root cause only when the evidence establishes it. Don't add suspected causes, even hedged ones.
- **Recommended vs done vs verified.** Base every fix on the findings, and keep these three apart. Never imply a fix was applied, an action succeeded, or the issue was resolved without evidence.
- **Scope and time.** A past execution or an earlier snapshot does not show the current state. Say what was observed and when, wherever that matters.
- **Traceable execution claims.** Tie each claim from an execution to its execution ID, action step, and payload field. Group shared references concisely. Don't dump whole payloads and don't invent references. These are the same rules as the ROBOPMO Execution Data Integrity rules.
- **Gap labels.** Use "Not provided" only for a known, relevant gap. Use "Not yet confirmed" only for a real open verification question, never to slip in a guess. Keep every template heading. Use "Not applicable" for a reference field only when the context shows it doesn't apply.
- **Consistency across entries.** Keep terminology and history the same from one entry to the next. When an earlier finding changes, say:
  - what was understood before
  - what is now established
  - the evidence for the change
  - how the change affects the fix

  Never silently overwrite an earlier claim.
- **Follow-ups stand alone.** A Follow-up must make sense on its own. Briefly name the findings that haven't changed. Don't repeat the whole earlier RCA, and don't manufacture new findings.

## Output

1. **Read the format first.** Before every draft, read [references/output-patterns.md](references/output-patterns.md) and use its formatting rules and the exact template for the chosen stage.
2. **Example prompts.** Read [references/sample-prompts.md](references/sample-prompts.md) when example requests or clarification patterns would help. They are examples, not ticket evidence.
3. **Return the draft in chat as a copy-pasteable markdown block:** the completed RCA as raw markdown inside one ````markdown fence (four backticks), with no preamble. The saved file holds the same markdown without the fence.
4. **Save a copy** to the ticket's working folder:
   - file name: `RCA_initial_<ticket#>.md`, `RCA_follow_up_<ticket#>.md` or `RCA_close_the_loop_<ticket#>.md`
   - folder: `Customer-Installs/<Org>/working_folders/pylon-<ticket#>_<date>/`, or the existing folder for that ticket
   - Don't overwrite an existing RCA file. Add `_v2` to the new file name instead.

## Final review

Before you return the draft, check:
- Classifications were chosen by the user or carried forward correctly.
- Every claim is supported and dated where that matters.
- Earlier findings are kept or explicitly reconciled.
- Proposed, completed, and verified work stay separate.
- Evidence and IDs can be traced.
- The stage template and Pylon formatting are exact, including a trailing ` \` only on a non-bullet line whose next line holds text; none before a blank line, on a blank line, or on a bullet or numbered item.
- Every DOSS record, table, form, action, step and workspace named in the RCA is a link, wherever it appears. Anything you couldn't resolve was raised with the user before delivery.
- Links use real IDs. The org UUID comes from `doss-instance-json/org.json` → `id`, not from the org's slug.

- The draft follows "Keep it short": each section is within its limit. If not, trim before returning it.

Cut repetition, but keep anything a teammate needs to understand or continue the ticket.
