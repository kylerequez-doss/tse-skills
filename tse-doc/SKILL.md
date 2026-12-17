---
name: tse-doc
description: Write a TSE doc for a DOSS customer ticket as a Claude artifact web page, always in the same fixed look (sticky table of contents, finding as title, four figure cards, per-process flow charts, status pills) built from this skill's own template and components. Kinds: design doc (a scoped build of workflows, endpoints, apps, tables or integrations, 12 fixed sections) and handoff (an investigation passed to someone else, 4 fixed sections, no build promised). Use when the user says /tse-doc, /tse-doc design, /tse-doc handoff, /tse-design-doc, "write a design doc", "make a design doc artifact", "scope this build as a doc", "write a handoff", "hand this off", or asks to turn a ticket investigation into a page for Aaron or the team.
---

# TSE doc

Turn the investigation already done in this session into one artifact page. Aaron and other TSEs read it without having seen the chat, so every fact stands on its own, with links.

The page always looks the same. Its look comes only from `references/template.html` and `references/components.md`, never from an earlier artifact or from memory. Its contents come from the section list of the doc kind below.

## 1. Pick the kind

An argument names the kind: `/tse-doc design` or `/tse-doc handoff`. Without one, pick it from the ask:

| The ask | Kind | Sections |
|---|---|---|
| Scope or plan a change: "design doc", "scope this build", a fix that needs approval before building | **Design doc** | 12, fixed (section 4) |
| Pass on what was found: "handoff", "hand this off", "write it up for the team", an investigation with no agreed build | **Handoff** | 4, fixed (section 5) |

If the ask fits neither, or both, ask once: "Design doc (a build to approve) or handoff (what I found)?" Never mix the two section lists, and never add a section that isn't on the list.

## 2. Inputs

- **Ticket and org:** Pylon ticket number, requester, owner (the user, a TSE), and the Customer-Installs org. No ticket → write `no Pylon ticket yet` and go on. Org unclear → ask once.
- **Evidence:** only what this session found (`robopmo`, `doss sql`, configbase code, the org mirror, screenshots the user shared, earlier tickets). Do not investigate further unless a fact a required section needs is missing; then ask for all missing facts in one message.
- **This skill builds and deploys nothing.** It writes the page and creates or updates the artifact.

## 3. Build the page

1. Copy `references/template.html` to the output path (section 8). Never change its `<style>` block, its two scripts or its sidebar markup.
2. Fill the five slots:
   - `{{TITLE}}`: `<Org short name> <subject in 2–5 words>`, e.g. `Acme Shopify CA Dec 16 gap`. The same words are the artifact title.
   - `{{SEARCH}}`: 2–4 plain sentences, under 600 characters: what the page is, its sections, and "Laid out as an engineering design doc with a sticky table of contents." No customer, person or ticket names.
   - `{{TOC_ITEMS}}`: one TOC item per section, as in components.md.
   - `{{FOOTER}}`: the four-line footer, as in components.md.
   - `{{SECTIONS}}`: the sections of the chosen kind, in order, each with its fixed `id` and title.
3. Use only the components in `references/components.md`, as written there. Each section below names which ones it uses.
4. `references/example-kehe-asn.html` is a finished design doc, kept to show tone and density. Do not copy its CSS or layout from it: the template is the source.

## 4. Design doc: 12 sections

Section ids, titles and TOC labels are fixed. Drop a section only when it truly has nothing (say why in one line in the summary `.ask`), and renumber the rest.

| # | id · TOC label | Title | Contents and components |
|---|---|---|---|
| — | `summary` · Summary | — | Summary block (lead `… · Design doc`), then the Contents table |
| 1 | `background` · 1. Background | Background and requirements | 1 paragraph: who reported what, when, which records (linked). A `stack` table of how it works today if it changed over time. Then `<h3 class="sec">Current limitations</h3>` and 2–5 bullets |
| 2 | `approach` · 2. Approach | Approach and rationale | `stack` table: Decision · Rationale, 3–6 rows |
| 3 | `solution` · 3. Solution | Solution overview | Stage cards (2–3 parts), then `<ul style="margin-top:14px">` with `Status:`, `In scope:`, `Out of scope:` |
| 4 | `process` · 4. Process | Process and system flow | `4.1 End-to-end process` as an `ol.l` (3–6 steps); then `4.2`, `4.3`, … one flow chart per DOSS process, as "Flow charts" below says |
| 5 | `data` · 5. Data | Data assessment | 1 sentence of scope, then the records and volumes the decision rests on: a table, or Two columns. Execution ids, row counts, dates |
| 6 | `coverage` · 6. Field coverage | Field coverage | `p.sub` line, `stack` table: Field · Source or old value · Status pill. End with `<p class="note" style="margin-top:10px"><b>Gap summary:</b> …</p>` |
| 7 | `design` · 7. Design changes | Design changes | `7.<n> <code>path</code>` subsection per file or object, 1–3 sentences each. End with a `.note`: "No schema change." or the schema change |
| 8 | `build` · 8. Build plan | Build plan | `Part 1 — <name>`, `Part 2 — …` checklists. Always include: lock, worktree, tests, `doss check`, scoped `deploy --plan`, deploy with named approval, verify the first run |
| 9 | `testing` · 9. Testing | Testing | See "Testing section" below |
| 10 | `questions` · 10. Open questions | Open questions | `stack` table: # · Question · Owner · Status pill (`p-warn` "Open · blocker" for blockers) |
| 11 | `risks` · 11. Risks | Risks | `stack` table: Risk · Mitigation · Status pill |
| 12 | `refs` · 12. References | References | Bullets: Ticket (+ related) · Records · Workflows/actions · Code paths · Evidence files |

## 5. Handoff: 4 sections

A handoff reports what was found and what is still open. It is not a plan.

| # | id · TOC label | Title | Contents and components |
|---|---|---|---|
| — | `summary` · Summary | — | Summary block (lead `… · Handoff`). The `.ask` ends with what changed in production (usually "Nothing has been changed in production."). No Contents table |
| 1 | `process` · 1. What happened | What happened | 1–2 paragraphs: the records and the cause, in order of events, with `code` paths where the cause is in code. Then `1.1`, `1.2`, … one flow chart per DOSS process involved, as "Flow charts" below says (lanes "Today" and "Expected" for a process that misbehaves). Optional `.note` for a side effect |
| 2 | `data` · 2. The numbers | The numbers | 1 sentence on how the numbers were obtained. A table of the records or events behind them (with a Total row when amounts add up). Then `<h3 class="sec">Where the <gap> goes</h3>` and a `stack` table: Part · Amount · Status pill (`p-bad` Defect for confirmed, `p-warn` Inferred for unconfirmed) |
| 3 | `next` · 3. Next steps | Next steps | One `checks` list: finished checks as `li.done`, then what is still open |
| 4 | `refs` · 4. References | References | Bullets: Org (name, env, id, configbase path) · Records not already linked · Code paths · How to reproduce |

Handoff rules:

- **Promise nothing.** No "I'll fix", "we will ship", dates or release names. Open items say what is open: "Confirm …", "A fix would change …", "Check other … for the same pattern".
- No Approach, Solution, Build plan, Testing, Risks or Open questions sections. An open question is an unticked item in Next steps.
- What the user confirms later (a source, an answer) becomes a `li.done` item and replaces the matching inference everywhere on the page.

## Flow charts

Every DOSS process the page mentions, changes or creates gets its own flow chart. A process is anything that runs in DOSS: a workflow, an endpoint, an app action or button, an integration sync or EDI flow, a report or query, a form, a status cascade, or a manual step people do in DOSS. Never fold two processes into one chart, and never describe a process in prose only.

| The process on this page | Chart | Lanes |
|---|---|---|
| **Changed** by the build or fix | Two lanes, side by side | Design doc: "Before" and "After the build". Handoff: "Today" and "Expected". The left lane is always the past or current behaviour, step by step, so the reader sees exactly what changes |
| **New**, created by the build | Two lanes, side by side | "Before (no <process>)": what happens today without it, even if that is a manual step or nothing. "After the build": the new process |
| **Removed or turned off** | Two lanes, side by side | "Before": how it ran. "After the build": what replaces it, or "Nothing runs" |
| **Unchanged**, but the reader needs to see how it works | One lane | "How it works today" |

Rules:

- Each chart has its own subheading, numbered in its section: `<h3 class="sec">4.2 <Process name> · <code>path/or-id</code></h3>`, then one sentence saying whether it is changed, new, removed or unchanged.
- In two-lane charts, start both lanes with the same trigger box, so the difference lines up. Mark what differs: `.nd chg` and `.ar new` for new or changed steps, `.nd bad` and `.ar bad` for the broken or missing step in the past lane.
- Show past behaviour as it really ran, from code, run logs or records in this session, including the wrong outcome where there is one (e.g. "order nets −22.55 CAD"). If the past behaviour isn't known, write "Not confirmed" in that box and list it as an open question.
- 3–6 boxes per lane. A process with more steps is split at a natural hand-off into two charts.
- Order the charts as the processes run, end to end.

## Testing section

Section 9 is a checklist a reviewer can scan, so every case is one row with its result, not prose.

**Summary line** first, as a `.note` paragraph: counts by status and the last test date, e.g. `12 cases · 9 passed · 0 failed · 3 not run · last tested 2026-12-13`.

**9.1 Test log**: one row per test case, in this column order, `class="stack"`:

| Column | What goes in it |
|---|---|
| # | T1, T2, … (stable ids, so questions and risks can cite them) |
| Test case | The situation, in one line: input and condition |
| Type | `Unit test` (configbase test), `Dry run` (logs only), `Sample send` (to the TSE or customer only), `Live` (real run), `Manual check` (an inbox, a screen, a record) |
| Expected | What should happen |
| Actual result | What did happen, with the number or value seen; `—` if not run |
| Date | The date it ran (YYYY-MM-DD); `—` if not run |
| Status | Pill: `p-ok` Pass, `p-bad` Fail, `p-warn` Partial or Pass with a finding, `p-dim` Not run, `p-acc` Blocked (name the question, e.g. "Blocked · Q6") |
| Evidence | Test file (`tests/<name>.test.ts`), run or execution id, commit, record link, or the inbox/screen checked |

Order rows by build part, then by type (unit tests first, then dry runs, sample sends, live). Cases written before anything ran stay in the log as `Not run`; update their cells as tests happen rather than adding new rows. A failed or partial case links its follow-up (an open question or risk number).

**9.2 Run log**: one row per platform run used as evidence, newest first, `class="stack"`:

| Column | What goes in it |
|---|---|
| Date | YYYY-MM-DD HH:MM UTC |
| Workflow | Its logical id, linked to its admin page |
| Run id | Execution id in `code` |
| Mode | Dry run, review/sample, manual live, scheduled |
| Checked | Records read (e.g. "76 invoices") |
| Result | The outcome in numbers (e.g. "70 would send, 6 skipped, 1 sample sent") |
| Notes | Findings, with the T#/Q# they feed |

Omit 9.2 only when nothing has run on the platform yet; say so in the summary line instead.

```html
<section id="testing">
  <h2>9. Testing</h2>
  <p class="note">8 cases · 5 passed · 0 failed · 3 not run · last tested 2026-12-13</p>
  <h3 class="sec">9.1 Test log</h3>
  <div class="scroll"><table class="stack">
    <thead><tr><th>#</th><th>Test case</th><th>Type</th><th>Expected</th><th>Actual result</th><th>Date</th><th>Status</th><th>Evidence</th></tr></thead>
    <tbody>
      <tr><td>T1</td><td>Invoice 35 days past due, balance in QBO</td><td>Unit test</td><td>One 30-day reminder</td><td>One 30-day reminder</td><td>2026-12-13</td><td><span class="pill p-ok">Pass</span></td><td><code>tests/past-due-invoice-reminders.test.ts</code></td></tr>
      <tr><td>T6</td><td>Same invoice on the next day's run</td><td>Unit test</td><td>No second email</td><td>—</td><td>—</td><td><span class="pill p-dim">Not run</span></td><td>Go-live version</td></tr>
    </tbody>
  </table></div>
  <h3 class="sec">9.2 Run log</h3>
  <div class="scroll"><table class="stack">
    <thead><tr><th>Date</th><th>Workflow</th><th>Run id</th><th>Mode</th><th>Checked</th><th>Result</th><th>Notes</th></tr></thead>
    <tbody>…</tbody>
  </table></div>
</section>
```

When updating an existing doc, update 9.1's Actual result, Date and Status cells, add any new 9.2 rows, and refresh the summary line and the footer date.

## 6. Writing rules

- The `h1` states the finding with its number. Section openings state their point. No "This document outlines…".
- Short and specific: numbers, dates, ids, names. Sentences under 25 words, paragraphs ≤ 3 sentences.
- Each fact once. A number in a figure card may appear again only where its parts are broken down.
- Link every DOSS record, workflow, action and execution, and every Pylon ticket (components.md, "Links and code"). Configbase files as `code` paths.
- Facts only from the session. Anything unconfirmed is marked `Inferred` (handoff) or goes in Open questions (design doc), never stated as true. Follow the Execution Data Integrity rules for execution data.
- Footer status and the design doc's section 3 say plainly what is built, deployed or only scoped.
- Times: UTC with `UTC`, or the org's local zone with its abbreviation (`MT`); never unlabelled.
- No AI or tool mentions in the page text.

## 7. Check before saving

Go through this list every time, and fix anything that fails:

- [ ] The kind matches the ask; the sections are exactly that kind's list, in order, with the fixed ids and titles.
- [ ] TOC items match the sections one for one.
- [ ] `<style>`, scripts and sidebar markup are unchanged from the template; no `{{` left.
- [ ] Summary has the lead line, a finding `h1`, one `.ask` and exactly 4 figure cards.
- [ ] Every DOSS process mentioned, changed or created has its own flow chart; every changed, new or removed process shows its past behaviour in the left lane.
- [ ] Only components from components.md; pills use only their allowed words.
- [ ] Every record and ticket named is linked.
- [ ] Handoff: no promise of a build, release or date anywhere.

## 8. Save and create the artifact

1. Write the page to `~/Customer-Installs/<Org>/working_folders/<YYYY-MM-DD>-<ticket-or-topic>/<short-name>-design.html` (`-handoff.html` for a handoff). Create the folders if needed.
2. Create the artifact with `publish_files` (`as`: `index.html`, title = `{{TITLE}}`, icon `document`). To update it, pass its slug and the last version as `base_version`, from the same file.
3. If `publish_files` says the file can't be attached, `~/Customer-Installs` isn't readable in this session. Ask the user to type `/add-dir ~/Customer-Installs`, then retry. Never copy the file elsewhere to get around this.
4. Reply in one line saying the artifact was created (or updated) and is private to the user, with the raw URL on its own line. The user's terminal can't open markdown links. Offer a Slack or Pylon note to the team as a follow-up; don't write one unless asked.
