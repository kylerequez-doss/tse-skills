---
name: tse-design-doc
description: Write and publish a TSE design doc for a DOSS customer ticket or build (a scoped change to workflows, endpoints, apps, tables or integrations) as a Claude artifact web page, using the Neon Logistics page's look and the Hulken design doc's 12-section structure. Use when the user says /tse-design-doc, "write a design doc", "make a design doc artifact", "scope this build as a doc", or asks to turn a ticket investigation into a design doc for Aaron or the team.
---

# TSE design doc

Turn the investigation already done in this session into one published design-doc page. It is read by Aaron and other TSEs who never saw the chat, so every fact stands on its own, with links.

## Inputs

- **Ticket and org:** the Pylon ticket number, requester, owner (the user, a TSE), and the Customer-Installs org. If the ticket or org is unclear, ask once.
- **Evidence:** what this session already found: `robopmo` output, configbase code on `origin/main`, the org mirror, SPS/integration screenshots the user shared, old-org audits, earlier Pylon tickets. Do not investigate further unless a fact the doc needs is missing; if so, ask for all missing facts in one message.
- **Nothing is built or deployed by this skill.** It only writes and publishes the page.

## Look: copy the reference page's CSS

Start from `references/example-kehe-asn.html` (the same UI as https://claude.ai/artifact/8EfoG5H5cKT7Q6yvPR9Kqv). Keep its `<style>` block and script unchanged; replace only the content.

- 200px sticky "On this page" TOC (chip bar on phone) with a ticket footer: `<Org> · Pylon #<n>` link, Requester, Owner, `Scoped <date> · <status>`.
- Summary: lead line `<Org> · Pylon #<n> · Design doc`, an `h1` that states the finding, one `.ask` paragraph, four `.fg` figure cards (`.hot` = the problem number, `.good` = proof something works).
- Stage cards (`.pipe` / `.st`, `.blk` = blocked or conditional) for the solution parts.
- Current vs future flow as the HTML chart (`.chart .cols .fl .nd .ar`; `.chg`/`.new` = new, `.bad` = gap) with the `.key` legend. No mermaid.
- Plain tables with `class="stack"` for wordy ones; `.pill` for statuses (`p-ok`, `p-warn`, `p-bad`, `p-acc`, `p-dim`); `.checks` lists for build plans (`li.done` for finished steps).
- Doss ARP oklch colours, Inter + Geist Mono, light and dark both readable. Keep the `claude:search` meta, rewritten for the new page.

## Contents: the Hulken 12 sections

Mirror https://claude.ai/artifact/Tp8XAwMRoGo3uqAuxmXK89, in this order. Drop a section only if it truly has nothing; renumber if you do.

| # | Section | What goes in it |
|---|---|---|
| — | Summary + Contents | Finding as title, one paragraph, figure cards, then a linked Contents table (# · Section · Covers) |
| 1 | Background and requirements | The report (who, when, which records), how it works today (a small table if it changed over time), then **Current limitations** bullets |
| 2 | Approach and rationale | Table: Decision · Rationale |
| 3 | Solution overview | Stage cards per part, then Status / In scope / Out of scope bullets |
| 4 | Process and system flow | 4.1 end-to-end numbered steps; 4.2 current vs 4.3 future as the side-by-side HTML chart |
| 5 | Data assessment | The records/volumes the decision rests on, and the evidence (with execution ids, SPS docs, row counts) |
| 6 | Field coverage | Field-by-field table: field · source/old value · status pill; end with a one-line gap summary |
| 7 | Design changes | 7.x subsections per file or object (`code` paths), plus "No schema change" or the schema change |
| 8 | Build plan | Part 1 / Part 2 `.checks` lists; include lock, check, scoped plan, deploy with approval, verify |
| 9 | Testing | Table: Case · Expected |
| 10 | Open questions | Table: # · Question · Owner · Status (blockers marked) |
| 11 | Risks | Table: Risk · Mitigation · Status |
| 12 | References | Ticket and related tickets, records, workflows/actions, evidence files |

## Writing rules

- Short and specific: numbers, dates, ids, names. Sentences under 25 words. No "This document outlines…".
- Link every DOSS record, workflow, action and table (`https://app.doss.com/record/<id>`, `https://admin.doss.com/organization/<org>/…`), every Pylon ticket. Configbase files as `code` paths.
- Facts only from the session; anything unconfirmed goes in Open questions, never stated as true. Follow the Execution Data Integrity rules for any execution data.
- Status in the footer and section 3 says plainly what is built, deployed or only scoped.
- No AI or tool mentions in the page text.

## Publish

1. Write the page to `Customer-Installs/<Org>/working_folders/<ticket folder>/<short-name>-design.html`.
2. Publish with `publish_files` (title = short subject, icon `document`); republishing an existing doc uses its slug and base_version.
3. Reply with one line and the raw URL on its own line (the user's terminal cannot click markdown links). Offer the internal Slack/Pylon note to Aaron as a follow-up, not automatically.
