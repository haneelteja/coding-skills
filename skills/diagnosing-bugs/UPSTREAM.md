# Upstream

- Source:   https://github.com/mattpocock/skills
- Revision: 558baad
- Vendored: 2026-12-31
- Licence:  MIT, Copyright (c) 2026 Matt Pocock (LICENSE.txt, the repo's own file)
- Path:     `skills/engineering/diagnosing-bugs/`

`SKILL.md` and `scripts/hitl-loop.template.sh` are byte-identical to upstream. Only this
file and LICENSE.txt were added; `agents/openai.yaml` (Codex display metadata) was left
behind.

## What it adds here

Six phases, in order: build a feedback loop, reproduce and minimise, hypothesise,
instrument, fix with a regression test, clean up. The load-bearing claim is that **the loop
comes first** - before any hypothesis - and that the completion criterion for phase 1 is a
loop you can run unattended that actually goes red on this bug.

[[deploy-triage]] covers where to look when a deploy breaks: build logs, env vars, which
platform owns the failure. It does not say what to do once you are looking at a bug that
reproduces nowhere obvious. This does. They sit next to each other rather than on top of
each other.

It also has a **Redact** phase ahead of everything else: write `<REDACTED>` over every
secret before showing a command, an output or a captured artifact, and build loops against
env vars so the credential stays in the environment. That matches the rule this repo already
works under, and it is the only vendored skill that states it in its own body.

## The shell script

`scripts/hitl-loop.template.sh` is the human-in-the-loop template the skill's phase-1 list
names as a last resort: the agent runs it, the user follows prompts, captured answers print
back as `KEY=VALUE`.

It was read in full before vendoring. It is 45 lines, `set -euo pipefail`, two functions
(`step` prompts and waits on Enter, `capture` reads an answer into a variable), and an
editable example block. **No network access, no file writes, no `eval`, nothing to install.**
Its comments make the right division explicitly: capture observations, leave signing in to
the user.

One portability note: `printf -v` is a bash builtin, so this needs the Bash tool on this
machine, not PowerShell. The header already says `bash hitl-loop.template.sh`.

## Dangling references, checked

`SKILL.md` names `scripts/hitl-loop.template.sh` twice, which is here. It also reads
`GLOSSARY.md` and ADRs "if it exists" - neither exists in these repos, so that is a
conditional no-op. Nothing else is referenced.

## Re-syncing

Re-clone with `scripts/fetch-repo.ps1`, copy
`skills/engineering/diagnosing-bugs/{SKILL.md,scripts/hitl-loop.template.sh}` over these,
keep this file and LICENSE.txt. **Re-read the script before trusting a newer revision of
it** - it is the only executable anything in this repo vendors.
