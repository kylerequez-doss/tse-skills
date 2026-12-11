# RCA output patterns

Use the shared formatting rules and the selected stage template for every RCA draft. The code fences delimit templates only; fill them using the established ticket evidence and apply the formatting rules to the delivered draft.

## Writing and Pylon formatting

- Use the exact title, field names, section order, and stage-specific headings below. Bold titles, field labels, and narrative headings. Leave one blank line between logical blocks.
- Pylon joins consecutive lines into one. Use a trailing backslash on a next-line basis: end a line with a space and `\` (` \`) only when the line directly below it holds text, as with the classification fields and the reference fields. Never put one on a line followed by a blank line (the title, the last field of a block, headings, the last line of a paragraph), on a blank line, or at the end of a bullet or numbered item: Pylon shows each of those as a literal `\`, and in lists it also nests the next heading into the list. Lines inside triple-backtick excerpts get none.
- Use familiar, precise language. Explain specialized terms when needed. Connect technical findings to their practical effects; retain relevant reasoning, dependencies, and limitations.
- Use short paragraphs for explanations, bullets for distinct findings or multiple references, and numbered lists only when sequence matters. Avoid decorative banners, emojis, and tables in the RCA.
- Use descriptive named hyperlinks in this tested Pylon syntax: `[Descriptive label](https://...)`. Do not wrap URLs in angle brackets or links in backticks. Avoid square brackets within the label; use a hyphen instead, such as `Guardrail - Validate Invoice`.
- Use only known URLs or canonical DOSS URLs built from verified IDs. Do not invent IDs or job-execution URL patterns. Known patterns: action `https://admin.doss.com/organization/{org_id}/action/{action_id}`; step `https://admin.doss.com/organization/{org_id}/action-step/{step_id}`; workflow `https://admin.doss.com/organization/{org_id}/workflow/{workflow_id}`; table `https://app.doss.com/table/{table_id}`; record `https://app.doss.com/record/{row_id}`; form `https://app.doss.com/form/{form_id}`; workspace `https://app.doss.com/workspace/{workspace_id}`.
- Every DOSS record named in the RCA is linked by its record number, e.g. `[SO-12313](https://app.doss.com/record/{row_id})`, every time it appears, including in narrative and bullets. See "Link every DOSS record" in SKILL.md for how to resolve row IDs. The organization UUID is not its slug.
- Format record identifiers, execution IDs, technical field names, exact statuses, and short error messages as inline code. Do not code-format ordinary prose or the entire RCA. Keep linked labels separate from code-formatted IDs when both are needed.
- For Link to Job Execution, always give the full `inv_…` execution ID **and** its link, e.g. ``[Email Read & PDF Parsing - 2026-10-15 00:30 UTC](<url>) (`inv_…`)``. Build the link from `robopmo get-execution-detail <inv_id> --json`, using the first step row (`type: ACTION`):
  - v1 run (always use `execution-data`, never `job-data`): `https://workflows-runner.doss.com/data/restate/execution-data/{org_id}/{parentExecutionId}?createdAt={createdAt}`
  - `{org_id}` = the org UUID (`organizationId` in the output). `{parentExecutionId}` = the ACTION row's `parentExecutionId` (a UUID, not the `inv_` ID). `{createdAt}` = that row's `createdAt`, URL-encoded (`:` → `%3A`), e.g. `2026-11-12T04%3A00%3A01.089Z`.
  - Workflows v2 run: `https://admin.doss.com/organization/{org_id}/configbase/execution/{executionId}`.
  - Use the same link for every execution the narrative cites. If `parentExecutionId` or `createdAt` is missing, give the ID and say the link could not be built; never guess either value.
- Use fenced code inside the RCA only for relevant multiline error/payload excerpts (triple backticks).
- Deliver the completed RCA as raw markdown inside one outer ````markdown fence (four backticks, so inner triple-backtick excerpts don't close it). The user copies the block as-is into Pylon; nothing outside the fence belongs to the RCA.
- Put no preamble before the fenced RCA. After it, add at most one line with the saved file path. If clarification is required, ask before producing the completed draft.

## Initial

"What was happening" describes the reported issue, relevant business context, expected and actual behavior, and known impact. "What we found" explains supported findings and their evidence, including relevant unresolved verification gaps. "Proposed Fix" explains the evidence-backed recommendation, why it addresses the findings, dependencies, and needed verification. If findings do not support a fix yet, say so instead of guessing.

```text
RCA - Initial

Priority: \
Question Type: \
Module:

Workflow Link: \
Related Action Step Link: \
Related Table / Record: \
Link to Job Execution:

What was happening:

What we found:

Proposed Fix:
```

## Follow-up

"Current Status" describes where the issue stands based on the latest available evidence, including confirmed changes in behavior or impact. "New Findings / Changes to Previous Findings" presents new evidence and explicitly reconciles revisions. "Resolution Progress / Next Steps" describes completed work, observed results, remaining work, and any change to the proposed fix with its reason.

```text
RCA - Follow up

Priority: \
Question Type: \
Module:

Workflow Link: \
Related Action Step Link: \
Related Table / Record: \
Link to Job Execution:

Current Status:

New Findings / Changes to Previous Findings:

Resolution Progress / Next Steps:
```

## Close the Loop

"What was happening" summarizes the original issue and confirmed impact. "What we found" gives the final supported findings and explains changes from earlier RCAs. "What we did" describes actions actually completed, verified results, and relevant remaining limitations. The stage name does not establish that the root cause or resolution is confirmed.

This template intentionally omits Related Table / Record. Put relevant table or record links in the narrative without adding that field.

```text
RCA - Close the Loop

Priority: \
Question Type: \
Module:

Workflow Link: \
Related Action Step Link: \
Link to Job Execution:

What was happening:

What we found:

What we did:
```

