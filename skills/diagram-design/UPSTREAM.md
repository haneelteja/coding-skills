# Upstream

- Source:   https://github.com/cathrynlavery/diagram-design
- Revision: main @ faa9d4f
- Vendored: 2026-12-31
- Licence:  MIT, Copyright (c) 2025 Cathryn Lavery (LICENSE.txt, the repo's own file)
- Path:     `skills/diagram-design/` (skill version 2.6, per its own frontmatter metadata)

All 355 files under `skills/diagram-design/` were copied unedited: `SKILL.md`, 80 reference
documents, 263 example and template HTML files, and 12 Python helpers, about 7 MB. Only this
file, `LICENSE.txt` and `THIRD_PARTY_LICENSES.md` were added.

**On "byte-identical", precisely.** The checked-out files match upstream exactly, and 348 of
the 355 committed blobs hash the same as upstream's. Seven differ, in line terminators only:

```
assets/example-bar-dark.html        assets/example-gantt-dark.html
assets/example-datalake-dark.html   assets/example-line-dark.html
assets/example-datalake-full.html   assets/example-scatter-dark.html
assets/example-datalake.html
```

Upstream stores those seven with CRLF and the other 348 with LF - its own `.gitattributes`
pins only `SKILL.md`, so the seven are an inconsistency there rather than a choice. This
repo pins LF for everything (commit `4d8c651`), so they were normalised on commit. Strip
`\r` and the text is identical; nothing was edited. The repo-wide LF pin was kept rather
than carved out for them, because preserving an accidental CRLF in seven files is not worth
reintroducing the diff churn that pin exists to prevent.

This is by far the largest skill here, and the only one that ships working code rather than
prose. Both facts are the point of the sections below.

## Why it was vendored

Nothing else installed draws a diagram. [[graphify]] answers structural questions about a
codebase as text, [[impeccable]] and [[hallmark]] design interfaces, and the artifacts
server's own guidance covers diagrams only inside an artifact page. Architecture diagrams
for a README, a PR or a design doc had no skill at all.

Fifty-four diagram types, as self-contained HTML with inline SVG - no Mermaid, no build
step, no renderer to install for the HTML itself. That matters here because a diagram
committed as one HTML file keeps working without a toolchain.

## The third-party notice is not optional

`THIRD_PARTY_LICENSES.md` was copied in alongside the MIT licence because the skill
directory itself bundles other people's work, and the MIT text alone would under-attribute
it:

- **Tabler Icons** (MIT) and **Simple Icons** (CC0) - the icon sets in
  `references/primitive-icons.md` and `assets/icons.html`.
- **log-z/logos** (MIT) - the MySQL, Redis and StarRocks marks.
- **Instrument Serif** (OFL 1.1) - an outline in upstream's logo. No font file is bundled.

Brand logos remain their owners' trademarks; upstream states they are illustrative and
imply no endorsement. That statement travels with this copy.

## The twelve scripts, read before vendoring

16,021 lines of Python. They were checked for what they reach rather than read line by line,
and the findings are these:

- **`export_svg.py`** needs nothing but Python. **`export_png.py`** and **`export_pdf.py`**
  drive Playwright, which is installed on this machine for [[webapp-testing]]. Their only
  network access is Google Fonts (`fonts.googleapis.com`, `fonts.gstatic.com`) for
  typography, via a resolver rule that blocks every other host: `MAP * ~NOTFOUND` with those
  two excluded. Offline they warn and fall back.
- **`self_check.py`**, **`verify_geometry.py`** and **`verify_problem_investigation.py`** are
  local geometry and markup checkers. No network, no subprocess.
- **The four importers** (`drawio_extract.py`, `mermaid_extract.py`, `excalidraw_extract.py`,
  `plantuml_extract.py`) parse a file and emit HTML. No network.
- **`mcp_server.py`** is an MCP server over stdio, with no third-party dependencies and no
  socket. It is **dormant**: nothing registers it, so it never runs unless it is added to an
  MCP config deliberately. It reads only `.html` and `.htm` and writes only beside its
  source.

### One script reaches outward: `report_issue.py`

It drafts, and with `--submit` **files, a GitHub issue against
`cathrynlavery/diagram-design` using this machine's `gh` credentials**. That is the only
outward-facing action anywhere in this repo's skills.

It is well-behaved about it - a draft is printed by default, `--submit` is required to file,
every field is scrubbed (home and absolute paths reduced to a file name; emails, likely
secrets and IPv4 addresses redacted), a diagram contributes only its name and never its
contents, and without `gh` it prints a prefilled link instead of posting.

Even so: **filing an issue publishes text to a public repository under the user's GitHub
account.** Do not run it with `--submit` without asking first, whatever the skill body says.

## Spec notes

- The `description` is **1015 characters against the spec's 1024 limit** - nine to spare. It
  is a comma-separated list of all fifty-four types, tuned to the ceiling. It validates, but
  there is no room to add a type without cutting another.
- `references/presets/` is **two levels deep**, which the spec recommends against;
  `validate-skills.ps1` warns rather than fails, as it does for a long body.
- Frontmatter carries `metadata.version: "2.6"`, which is spec-legal: `metadata` is a
  defined field, and `version` sits inside it rather than at the top level.

## Re-syncing

Re-clone with `scripts/fetch-repo.ps1` and copy `skills/diagram-design/` over this
directory, keeping this file, `LICENSE.txt` and `THIRD_PARTY_LICENSES.md`. **Re-read the
scripts on any newer revision** - `report_issue.py` especially, since its behaviour is the
one thing here that leaves the machine.
