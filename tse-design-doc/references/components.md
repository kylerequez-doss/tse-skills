# Components

Every page is built only from these components, with the class names exactly as written. The CSS for all of them is already in `template.html`. Do not add CSS, inline styles (except the two `style="margin-…"` spacers shown below), new classes, SVG, images, mermaid or other libraries.

## Sidebar

**TOC item**: one per section, in page order. `href` is the section's fixed id (see SKILL.md). Label: `Summary` for the first; `<n>. <Short name>` for the rest.

```html
    <li><a href="#summary">Summary</a></li>
    <li><a href="#background">1. Background</a></li>
```

**Footer** (`{{FOOTER}}`): four lines joined by `<br>`. No ticket → `no Pylon ticket yet` in place of the link.

```html
<Org short name> · <a href="https://app.usepylon.com/issues?issueNumber=<n>">Pylon #<n></a><br>Requester <Name><br>Owner <TSE name><br><Scoped|Handoff> <YYYY-MM-DD> · <status in 2–4 words>
```

Status words: `nothing built` · `building` · `deployed <date>` · `waiting on <who>`.

## Summary block

Always the first section, `id="summary"`.

```html
<section id="summary">
  <div class="lead"><Org name> (<org slug>) · Pylon #<n> · <Design doc|Handoff></div>
  <h1><The finding, one sentence, with its number></h1>
  <p class="ask"><3–4 sentences: what was reported, what causes it, what is proposed or still open.></p>
  <div class="figs">
    <div class="fg hot"><b>$16.14</b><span>the problem number, with what it measures</span></div>
    <div class="fg good"><b>3 of 3</b><span>proof something works or was reproduced</span></div>
    <div class="fg"><b>…</b><span>neutral context</span></div>
    <div class="fg"><b>…</b><span>neutral context</span></div>
  </div>
</section>
```

- Exactly **4** figure cards. `<b>` holds a short number or value (≤ 10 characters); `<span>` says what it is in ≤ 10 words, and may link a record.
- `.hot` = the problem (at least one). `.good` = proof (optional). Never more than two `.hot`.

**Contents table** (design doc only), last thing in the summary section:

```html
  <h3 class="sec">Contents</h3>
  <div class="scroll"><table>
    <thead><tr><th>#</th><th>Section</th><th>Covers</th></tr></thead>
    <tbody>
      <tr><td>1</td><td><a href="#background">Background and requirements</a></td><td>≤ 8 words</td></tr>
    </tbody>
  </table></div>
```

## Section shell

```html
<section id="<fixed id>">
  <h2><n>. <Section title></h2>
  <p class="sub">Optional one-line framing.</p>
  …
</section>
```

Subheadings: `<h3 class="sec"><n>.<m> Title</h3>`. Muted remarks: `<p class="note">`.

## Tables

- Wordy tables (any cell over ~6 words): `<div class="scroll"><table class="stack">…</table></div>`. On a phone each row becomes a labelled card.
- Short tables (numbers, ids, ≤ 4 columns): `<div class="scroll"><table>…</table></div>`.
- Numbers and dates in cells: `<td class="num">`. A wrong or missing value: `<td class="num bad">` or `<td class="bad">`.
- A total row: `<tr><td><b>Total</b></td>…<td class="num"><b>186.00</b></td></tr>`.

## Status pills

```html
<span class="pill p-ok">Pass</span>
```

| Class | Meaning | Allowed words |
|---|---|---|
| `p-ok` | fine, done, proven | Pass · Have · Done · Reproduced · Got ASNs |
| `p-warn` | needs a decision or is inferred | Decide · Inferred · Partial · Open · blocker |
| `p-bad` | broken or missing | Fail · Gap · Defect · Not covered |
| `p-acc` | an assumption or a block on someone | Assumed … · Blocked · Q<n> |
| `p-dim` | not started or neutral | Not run · Open · Checking |

A pill may be followed by a few plain words in the same cell: `<span class="pill p-bad">Gap</span> no SSCC counter (Q3)`.

## Stage cards

Two or three parts of a solution, side by side. `.blk` = blocked or conditional.

```html
<div class="pipe">
  <div class="st"><div class="n">Part 1 · <file or owner></div><h3><Part name></h3><p><One sentence.></p><span class="tag">to build</span></div>
  <div class="st blk"><div class="n">Part 2 · only if …</div><h3>…</h3><p>…</p><span class="tag">depends on Q3</span></div>
</div>
```

Tag words: `to build` · `built` · `deployed` · `to do` · `depends on Q<n>` · `waiting on <who>`.

## Flow chart

One chart per DOSS process (SKILL.md, "Flow charts" says which lanes). Each chart sits under its own `<h3 class="sec">` subheading.

**Two lanes** (changed, new or removed process): past behaviour on the left, new behaviour on the right. Each lane is boxes (`.nd`) joined by arrows (`.ar`). 3–6 boxes per lane. Use the same first box in both lanes so the difference is easy to see.

```html
<div class="chart"><div class="cols">
  <div class="fl">
    <div class="lane">Today</div>
    <div class="nd"><b>Short bold title</b>one line of detail</div>
    <div class="ar"><span>optional arrow label</span></div>
    <div class="nd bad"><b>What goes wrong</b>why</div>
  </div>
  <div class="fl">
    <div class="lane">After the fix</div>
    <div class="nd"><b>Short bold title</b>one line of detail</div>
    <div class="ar new"></div>
    <div class="nd chg"><b>What changes</b>why</div>
  </div>
</div>
<div class="key"><span><i class="k-ok"></i>works today</span><span><i class="k-chg"></i>new</span><span><i class="k-bad"></i>gap</span></div></div>
```

- Box classes: `.nd` = works, `.nd chg` = new or changed, `.nd bad` = the gap. Arrow classes: `.ar`, `.ar new`, `.ar bad`.
- A branch inside one lane (e.g. "from the main 3PL" / "from a kitter"): continue the lane and start the second branch with `<div class="ar bad" style="margin-top:14px"><span>label</span></div>`.
- The key always lists only the box kinds the chart uses, with these words.

**One lane** (unchanged process, shown for context): the same boxes and arrows without the `.cols` wrapper. Only plain `.nd` boxes and `.ar` arrows, so no key.

```html
<div class="chart"><div class="fl">
  <div class="lane">How it works today</div>
  <div class="nd"><b>Short bold title</b>one line of detail</div>
  <div class="ar"></div>
  <div class="nd"><b>Next step</b>one line of detail</div>
</div></div>
```

## Lists

- Numbered steps: `<ol class="l"><li>…</li></ol>`.
- Plain bullets: `<ul><li>…</li></ul>`. Labelled bullets: `<li><b>Status:</b> …</li>`.
- Checklists: `<ul class="checks"><li class="done">Done step</li><li>Open step</li></ul>`.

## Two columns

A short table beside its explanation:

```html
<div class="two">
  <div class="scroll"><table>…</table></div>
  <div><p><b>Label:</b> one or two sentences.</p><p class="note">Remark.</p></div>
</div>
```

## Callout

One per page at most, for a warning the reader must not miss:

```html
<p class="callout bad">Do not deploy until Q1 is answered: …</p>
```

## Links and code

- DOSS record: `<a href="https://app.doss.com/record/<id>"><name or short id></a>`.
- Workflow, action, execution: `https://admin.doss.com/organization/<org id>/…`.
- Pylon: `https://app.usepylon.com/issues?issueNumber=<n>` with text `Pylon #<n>` or `#<n>`.
- File paths, ids, slugs, column names, SQL fragments: `<code>…</code>`.
