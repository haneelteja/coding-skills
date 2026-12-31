# Upstream

- Source:   https://github.com/DietrichGebert/ponytail
- Revision: c018488
- Vendored: 2026-12-31
- Licence:  MIT, Copyright (c) 2026 DietrichGebert (LICENSE.txt, the repo's own file)

`SKILL.md` is byte-identical to upstream. Only this file and LICENSE.txt were added.

Upstream's own supply-chain warning -- install only from `DietrichGebert/ponytail` or
`@dietrichgebert/ponytail`, and it never ships `.exe` or `.dll` -- was checked against the
clone at this revision: no `.exe`, `.dll`, `.so` or `.dylib` anywhere in the tree.

## What was deliberately not installed

The plugin was not installed, so none of this is present:

- Three lifecycle hooks (`SessionStart`, `SubagentStart`, `UserPromptSubmit`). Far lighter
  than graphify's per-tool-call hooks, but still not needed for the prompt itself.
- The band and board: per-session cost, token and agent-time recording, written as CSVs
  under `~/.config/ponytail/band/` across every project.
- Four commands that duplicate what this machine already has: `/ponytail-review` and
  `/ponytail-audit` against `/code-review` and `/simplify`, `/ponytail-task-to-pr` against
  `/ship` and `/steward`, and `/ponytail-gain`, which only prints upstream's own benchmark
  figures rather than measuring anything local.

Consequence: the `lite | full | ultra | off` levels still read correctly from the skill
body, but nothing persists a chosen level. Upstream keeps it in
`hooks/ponytail-mode-tracker.js` and `~/.config/ponytail/config.json`. Here a level holds
only for as long as the conversation remembers being asked for it.

## Overlap with what is already installed

The core instruction -- smallest change that fully solves the task, no speculative
abstraction -- restates `~/.claude/CLAUDE.md` and [[karpathy-guidelines]] Principle 2. It was
vendored for the parts those do not have:

- The six-rung ladder, an ordered procedure rather than a principle: does it need to exist,
  already in this codebase, standard library or platform, an installed dependency, one line,
  then the minimum that works. "Never add a dependency for a few lines" is not stated
  anywhere else here.
- "Be lazy about the solution, never about the change itself" -- finish the callers, tests
  and fixtures the change breaks. A counterweight to the failure mode where minimal quietly
  becomes incomplete.
- The never-cut list: validation at trust boundaries, error handling that prevents data
  loss, security, accessibility. This bounds the global CLAUDE.md's "no error handling for
  impossible cases", the line there most liable to being over-applied.
- The `shortcut: <ceiling>, <upgrade path>` comment convention, which [[ponytail-debt]]
  harvests.

On precedence: the user's own CLAUDE.md governs, and its precedence block already orders
session instructions above project conventions above these. Where this skill and that file
say the same thing, neither adds authority; where this one is more specific, it is the
procedure, not a new rule.

## On the headline numbers

Upstream's README claims -53% code, -41% time, -26% cost, and that 98% of risky logic ships
with a test against 68% without. These are self-reported from upstream's own harness: 39
tasks, 5 runs each, Opus 5.5, with method and limits published in
`benchmarks/results/2026-10-07-agentic.md`. More candour than most, but it is the author's
benchmark of the author's product and is not independent. Nothing here was verified.

## Re-syncing

Re-clone with `scripts/fetch-repo.ps1`, copy `skills/ponytail/SKILL.md` over this one, keep
this file. `SKILL.md` carries `argument-hint`, which the Agent Skills spec does not define;
`validate-skills.ps1` warns rather than fails on it, because the spec never forbids extra
top-level keys. See `skills/skill-intake/references/spec.md`.
