# Third-party content

Skills in this repo that were not written here, with their licences. Everything else is
original work.

## Apache License 2.0

Vendored verbatim from [`anthropics/skills`](https://github.com/anthropics/skills) @
`719bc4d`, copied 2026-12-31. Each carries upstream's full terms in its own `LICENSE.txt`,
and is unmodified — see each skill's `UPSTREAM.md`.

- `skills/frontend-design/`
- `skills/webapp-testing/`

## MIT

Vendored verbatim, each with the upstream repo-root `LICENSE` copied in as `LICENSE.txt`
because neither upstream skill directory carries one. `SKILL.md` and bundled files are
byte-identical; `LICENSE.txt` and `UPSTREAM.md` are the only additions.

- `skills/humanizer/` — [`blader/humanizer`](https://github.com/blader/humanizer) @ `4440bf2`,
  Copyright (c) 2025 Siqi Chen.
- `skills/constraint-driven-development/` —
  [`addyosmani/agent-skills`](https://github.com/addyosmani/agent-skills) @ `abeb209`,
  Copyright (c) 2025 Addy Osmani. One of 26 skills in that repo; the rest were left out.

From [`multica-ai/andrej-karpathy-skills`](https://github.com/multica-ai/andrej-karpathy-skills)
@ `2c60614`, by forrestchang. MIT is declared in that repo's `package.json` and plugin
manifest; it ships no `LICENSE` file.

- `skills/karpathy-guidelines/references/examples.md` — verbatim copy of upstream
  `EXAMPLES.md`, with an attribution header prepended.
- `skills/karpathy-guidelines/SKILL.md` — original, but principles 1–4 and the
  anti-pattern table keep upstream's wording.

## Not vendored

The Agent Skills spec rules in `skills/skill-intake/references/spec.md` are a restatement
of <https://agentskills.io/specification>, not a copy of it.

## Re-syncing

None of the vendored copies track upstream. To update one, re-clone with
`scripts/fetch-repo.ps1` and copy over the directory, keeping its `UPSTREAM.md`.
