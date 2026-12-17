# TSE Skills

Claude Code skills for DOSS Technical Support Engineering (TSE). Each skill lives in its own folder with a `SKILL.md` and, if it needs them, `references/` and `scripts/`.

| Skill | Command | What it does | Needs |
|---|---|---|---|
| [tse](tse/SKILL.md) | `/tse` | Opens a Pylon ticket as its own herdr workspace: finds the ticket's Customer-Installs org, makes the ticket folder, and opens a "doss cli" tab and a "robopmo" tab, each running Claude. | herdr, robopmo, doss CLI, Pylon connector, `~/fds-configbases`, `~/Documents/ROBOPMO-Workspace/Customer-Installs` |
| [tse-rca](tse-rca/SKILL.md) | `/tse-rca` | Drafts an internal RCA (Initial, Follow-up or Close the Loop) for a post-go-live ticket in the team's Pylon RCA format. | Pylon connector |
| [tse-doc](tse-doc/SKILL.md) | `/tse-doc` (`design`, `handoff`) | Writes a TSE doc as a Claude artifact page: a design doc (12 sections, a build to approve) or a handoff (4 sections, what was found), always from the same template and components. | Claude artifacts connector |
| [tse-design-doc](tse-design-doc/SKILL.md) | `/tse-design-doc` | **Deprecated:** renamed to `/tse-doc`. Points there and will be removed later. | — |
| [tse-create-process-page](tse-create-process-page/SKILL.md) | `/tse-create-process-page` | Asks for each field of the process template, shows a draft, then creates the process page under the TSE Process Library index in Notion. | Notion connector, `curl` |
| [tse-update-process-page](tse-update-process-page/SKILL.md) | `/tse-update-process-page` | Lets you pick a process page and the fields to change, shows a before → after table, then rewrites only those sections and adds a revision-history row. | Notion connector |

## Install

Run the commands on the system **where Claude Code runs**. If you use Claude Code inside WSL, use the WSL commands. If you use it in PowerShell or the Claude desktop app on Windows, use the Windows commands.

You need Git first (check with `git --version`):

- **macOS:** `xcode-select --install`
- **Linux / WSL (Ubuntu):** `sudo apt install git`
- **Windows:** `winget install --id Git.Git -e`

### macOS, Linux and WSL (Terminal)

```bash
git clone https://github.com/kylerequez-doss/tse-skills.git ~/tse-skills
mkdir -p ~/.claude/skills
for s in ~/tse-skills/tse*/; do ln -sfn "${s%/}" ~/.claude/skills/"$(basename "$s")"; done
```

### Windows (PowerShell)

```powershell
git clone https://github.com/kylerequez-doss/tse-skills.git "$HOME\tse-skills"
New-Item -ItemType Directory -Force -Path "$HOME\.claude\skills" | Out-Null
Get-ChildItem -Directory "$HOME\tse-skills" -Filter "tse*" | ForEach-Object {
  New-Item -ItemType Junction -Path "$HOME\.claude\skills\$($_.Name)" -Target $_.FullName
}
```

This uses directory junctions, which need no admin rights or Developer Mode. The `tse` skill uses herdr and bash scripts, so it is meant for macOS, Linux or WSL.

Only want some skills? Link just those folders.

### Then

Restart Claude Code (or open a new session) and type `/tse` to check that the skills show up.

### Getting updates

The skills folder links to the clone, so pulling updates the skills:

- macOS / Linux / WSL: `git -C ~/tse-skills pull`
- Windows: `git -C "$HOME\tse-skills" pull`

Run the install loop again after a pull that adds a new skill folder.

`tse-design-doc` is deprecated and renamed to `tse-doc`. Its folder stays for now and only points to `/tse-doc`, so existing links keep working. Run the install loop after pulling to add `tse-doc`.

## Adding a skill

1. Make a folder named after the skill (`tse-<name>`) with a `SKILL.md` whose frontmatter `name` matches the folder.
2. Put supporting files in `references/` or `scripts/` inside that folder.
3. Add a row to the table above, commit and push.

## Process page layout (process-page skills)

Document info (team, created, last updated, video status) → Purpose → Scope (applies when / does not apply to) → Roles and responsibilities → Prerequisites → Procedure (+ decision points) → Walkthrough video → Known issues → References → Revision history (date, change, and who made it).

The live layout comes from the **Process Template (Baseline)** page in Notion. If the template changes, the skill follows the template and tells you that the skill file needs updating.
