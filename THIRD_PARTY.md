# Third-party content

Skills in this repo that were not written here, with their licences. Everything else is
original work.

## Apache License 2.0

Vendored verbatim from [`anthropics/skills`](https://github.com/anthropics/skills) @
`719bc4d`, copied 2026-12-31. Each carries upstream's full terms in its own `LICENSE.txt`,
and is unmodified — see each skill's `UPSTREAM.md`.

- `skills/frontend-design/`
- `skills/webapp-testing/`

Vendored verbatim from [`Graphify-Labs/graphify`](https://github.com/Graphify-Labs/graphify)
@ `ceb04c7`, copied 2026-12-31. Apache-2.0, Copyright 2026 Safi Shamsi and the Graphify
contributors, with MIT retained for portions contributed before that repo's relicensing. It
ships a `NOTICE` file, so `LICENSE.txt`, `LICENSE-MIT.txt` and `NOTICE.txt` are all carried
as Apache-2.0 section 4(d) requires.

- `skills/graphify/` — `SKILL.md` and `references/` unmodified. Its CLI is installed
  separately as `graphifyy` via `uv`; upstream's hooks were deliberately not installed, see
  that skill's `UPSTREAM.md`.

## MIT

Vendored verbatim, each with the upstream repo-root `LICENSE` copied in as `LICENSE.txt`
because neither upstream skill directory carries one. `SKILL.md` and bundled files are
byte-identical; `LICENSE.txt` and `UPSTREAM.md` are the only additions.

- `skills/humanizer/` — [`blader/humanizer`](https://github.com/blader/humanizer) @ `4440bf2`,
  Copyright (c) 2025 Siqi Chen.
- `skills/constraint-driven-development/` —
  [`addyosmani/agent-skills`](https://github.com/addyosmani/agent-skills) @ `abeb209`,
  Copyright (c) 2025 Addy Osmani. One of 26 skills in that repo; the rest were left out.

- `skills/ponytail/` and `skills/ponytail-debt/` —
  [`DietrichGebert/ponytail`](https://github.com/DietrichGebert/ponytail) @ `c018488`,
  Copyright (c) 2026 DietrichGebert. Two of 7 skills in that repo; the other five duplicate
  `/code-review`, `/simplify`, `/ship` and `/steward`, or only print upstream's own
  benchmark figures. The plugin, its three lifecycle hooks and its per-session cost and
  token recording were not installed.

- `skills/tdd/`, `skills/writing-for-agents/`, `skills/diagnosing-bugs/` and
  `skills/codebase-design/` —
  [`mattpocock/skills`](https://github.com/mattpocock/skills) @ `558baad`,
  Copyright (c) 2026 Matt Pocock. Four of roughly thirty skills in that repo; the rest were
  left out, including its `code-review` and `pr`, which duplicate `/code-review` and
  `git-pr-workflow`. Each directory's `agents/openai.yaml` — two lines of Codex display
  metadata — was not copied. `skills/diagnosing-bugs/scripts/hitl-loop.template.sh` is the
  only executable file vendored anywhere in this repo; it was read in full first and does
  nothing but prompt on a terminal.

- `skills/diagram-design/` —
  [`cathrynlavery/diagram-design`](https://github.com/cathrynlavery/diagram-design) @
  `faa9d4f`, Copyright (c) 2025 Cathryn Lavery. All 355 files of the skill directory,
  copied unedited: `SKILL.md`, 80 references, 263 example and template HTML files, and 12
  Python helpers (~7 MB). The checked-out files match upstream exactly; seven committed
  blobs differ in line terminators alone, because upstream stores those seven as CRLF and
  this repo pins LF — see that skill's `UPSTREAM.md`. **Upstream's `THIRD_PARTY_LICENSES.md` is carried in as well**,
  because the skill bundles Tabler Icons (MIT), Simple Icons (CC0), log-z/logos (MIT) and
  an Instrument Serif outline (OFL 1.1); the MIT text alone would under-attribute them.
  Brand marks in its icon set remain their owners' trademarks and imply no endorsement.

- `skills/careful/` — [`garrytan/gstack`](https://github.com/garrytan/gstack) @ `9d99243`,
  Copyright (c) 2026 Garry Tan. One of roughly seventy skills in that repo; `/guard`, the
  one originally wanted, is a thin combiner whose hooks point at sibling directories and
  cannot stand alone. Its `bin/` holds six executable files, read before vendoring: no
  network, no `eval`, one empty per-session marker file. **Its hook is deliberately not
  registered** — it costs about five seconds per shell command on this machine. See that
  skill's `UPSTREAM.md`.

From [`multica-ai/andrej-karpathy-skills`](https://github.com/multica-ai/andrej-karpathy-skills)
@ `2c60614`, by forrestchang. MIT is declared in that repo's `package.json` and plugin
manifest; it ships no `LICENSE` file.

- `skills/karpathy-guidelines/references/examples.md` — verbatim copy of upstream
  `EXAMPLES.md`, with an attribution header prepended.
- `skills/karpathy-guidelines/SKILL.md` — original, but principles 1–4 keep upstream's
  wording, and the anti-pattern table is upstream's `EXAMPLES.md` summary table with two
  of four rows byte-identical. See that skill's `UPSTREAM.md`.

## Not vendored

The Agent Skills spec rules in `skills/skill-intake/references/spec.md` are a restatement
of <https://agentskills.io/specification>, not a copy of it.

## Re-syncing

None of the vendored copies track upstream. To update one, re-clone with
`scripts/fetch-repo.ps1` and copy over the directory, keeping its `UPSTREAM.md`.
