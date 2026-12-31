# Upstream

- Source:   https://github.com/mattpocock/skills
- Revision: 558baad
- Vendored: 2026-12-31
- Licence:  MIT, Copyright (c) 2026 Matt Pocock (LICENSE.txt, the repo's own file)
- Path:     `skills/productivity/writing-for-agents/`

`SKILL.md` and `SKILL-MECHANICS.md` are byte-identical to upstream. Only this file and
LICENSE.txt were added; `agents/openai.yaml` (Codex display metadata) was left behind.

## Why this one matters most here

This repo is now fourteen-plus skills that load into every session, and the thing that
decides whether any of them fires is a single `description` string. Until now there was no
written account of how to word one. [[skill-intake]] says how to get a skill *in*; this says
how to make it *reachable*.

The idea it turns on is the **context pointer**: a description, or a line in `CLAUDE.md`
naming a doc, is a reference held in context that encodes the condition for reaching
out-of-context material. Its *wording*, not its target, decides when the agent reaches the
material. So a must-have target behind a weakly worded pointer is a variance bug - sharpen
the wording before inlining the material. That is a precise diagnosis of the failure this
repo is most exposed to.

It also names the trade every skill here pays: **the two loads.** Permanent context load for
a model-invoked skill's always-resident description, against cognitive load for a
user-invoked one the human must remember exists. Fourteen descriptions is fourteen standing
costs, and this is the first thing here that says to count them.

## A field the validator does not know

`SKILL-MECHANICS.md` tells you to set `disable-model-invocation: true` for a user-invoked
skill. That is a real Claude Code frontmatter field, but the Agent Skills spec does not
define it, so `scripts/validate-skills.ps1` will emit a warning if a skill here ever uses
it - the same warning [[ponytail]] already draws for `argument-hint`. The warning is
informational: the spec is silent on extra top-level keys rather than forbidding them. See
`skills/skill-intake/references/spec.md`.

The advice itself does not apply to anything currently in this repo: every skill here is
model-invoked on purpose, because the point of the symlink setup is that sessions find them
without being told.

## Re-syncing

Re-clone with `scripts/fetch-repo.ps1`, copy
`skills/productivity/writing-for-agents/{SKILL.md,SKILL-MECHANICS.md}` over these, keep this
file and LICENSE.txt.
