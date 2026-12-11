# Sample RCA prompts

These examples illustrate how to request the skill using investigation context already in the session. They are not evidence for a ticket. Bracketed text is user-supplied content, not content to invent.

## Initial RCA

> Use /tse-rca to generate an Initial RCA for the ticket we just investigated. Use the ROBOPMO findings and my clarifications in this session. Priority: P1. Question Type: Workflow Issue. Module: Order Management.

The supplied classifications apply to this example request only. Select the Initial template and use only the actual ticket evidence in the session.

## Missing classification values

> Generate an Initial RCA from this session's ticket investigation. I have not selected Priority, Question Type, or Module yet.

Ask for the missing selections together using the allowed values in SKILL.md before producing the completed draft. Do not infer classifications from the investigation.

## Follow-up with an earlier RCA in context

> Generate a Follow-up RCA for this ticket using the new findings since the Initial RCA above. Carry forward its classification fields and explain what changed.

Use the Follow-up template. Preserve the earlier factual account, incorporate supported new evidence, and identify relevant unchanged findings briefly.

## Follow-up with a supplied prior RCA

> Here is the previous RCA for this ticket: [paste previous RCA]. Generate the Follow-up using that entry and the additional evidence already gathered in this session.

Use the supplied entry for classification continuity and comparison. If the preceding RCA is unavailable, ask for it rather than claiming to have checked continuity.

## A revised finding

> Draft the Follow-up RCA. Our latest evidence in this session changes a finding in the previous RCA. Explain the earlier understanding, the revised finding, the evidence behind the change, and how it affects the proposed fix.

Use only a revision established by the actual session evidence. Do not manufacture a contradiction or a new root cause to satisfy the wording of the prompt.

## Close the Loop

> Generate the Close the Loop RCA from the previous entries and the completed work documented in this session. Include the verification results we actually observed and any relevant remaining limitations.

Use the Close the Loop template, including its intentional omission of the Related Table / Record field. The request for closure is not itself evidence of a verified resolution.

## Explicit classification change

> Generate a Follow-up RCA for this ticket. Change Priority to P1 as requested; keep Question Type and Module from the preceding RCA.

Apply the explicit change, preserve the other classifications, and explain the change in the narrative when relevant to continuity. Do not invent a reason for the new priority.
