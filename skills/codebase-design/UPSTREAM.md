# Upstream

- Source:   https://github.com/mattpocock/skills
- Revision: 558baad
- Vendored: 2026-12-31
- Licence:  MIT, Copyright (c) 2026 Matt Pocock (LICENSE.txt, the repo's own file)
- Path:     `skills/engineering/codebase-design/`

`SKILL.md`, `DEEPENING.md` and `DESIGN-IT-TWICE.md` are byte-identical to upstream. Only
this file and LICENSE.txt were added; `agents/openai.yaml` (Codex display metadata) was left
behind.

## Why it was vendored

Mostly because [[tdd]] depends on it. That skill tells the agent to confirm seams before
writing a test, and when the shape of the interface is itself in question it calls this
skill by name for the vocabulary. Vendoring `tdd` without this would have left its central
instruction pointing at nothing.

On its own it is a **glossary with teeth**: module, interface, depth, seam, adapter,
leverage, locality, used exactly, with an explicit instruction not to substitute "component",
"service", "API" or "boundary". It also carries a "Rejected framings" section, which is
unusual and useful - it says which common readings of deep modules are wrong rather than
only which are right.

## Overlap with what is already installed

It argues for a small interface over a lot of behaviour. [[ponytail]] and
`~/.claude/CLAUDE.md` argue for the smallest change that solves the problem. These pull in
the same direction most of the time but not always: a deep module is sometimes more code
now for less code at every call site later, and the global CLAUDE.md's "no abstractions for
single-use code" is the limit on that. Where the two disagree, the precedence block in
`~/.claude/CLAUDE.md` governs - this is a reference to consult, not a rule that outranks it.

Its "Designing for testability" section also overlaps [[tdd]]'s seams section, by design:
the two were written to share vocabulary, and `tdd` defers here for the terms.

## Re-syncing

Re-clone with `scripts/fetch-repo.ps1`, copy
`skills/engineering/codebase-design/{SKILL.md,DEEPENING.md,DESIGN-IT-TWICE.md}` over these,
keep this file and LICENSE.txt.
