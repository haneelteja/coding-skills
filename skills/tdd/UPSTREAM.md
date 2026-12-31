# Upstream

- Source:   https://github.com/mattpocock/skills
- Revision: 558baad
- Vendored: 2026-12-31
- Licence:  MIT, Copyright (c) 2026 Matt Pocock (LICENSE.txt, the repo's own file)
- Path:     `skills/engineering/tdd/`

`SKILL.md`, `tests.md` and `mocking.md` are byte-identical to upstream. Only this file and
LICENSE.txt were added. `agents/openai.yaml` was left behind: two lines of Codex display
metadata (`display_name`, `short_description`), which Claude Code never reads.

## Why this and [[tdd-workflow]] both exist

They were written for different questions and do not overlap much once read side by side.

This skill is the **discipline**: what a good test is, seams and the rule that no test is
written at a seam the user has not confirmed, the four anti-patterns, and the rules of the
loop. None of it mentions a framework.

[[tdd-workflow]] is the **mechanics on this machine**: which runner, how to test App Router
code, how to stub `@supabase/ssr`, how to prove tenant isolation against the local stack,
and what Playwright is actually installed.

When this was vendored, `tdd-workflow`'s description was narrowed so the two do not compete
for the same trigger, its own "The loop" section was replaced by a pointer here, and its
anti-pattern list was cut to the ones this skill does not already carry. Four ideas here
have no counterpart there, which is why it was worth vendoring rather than paraphrasing:

- **Seams, confirmed before writing.** "No test is written at an unconfirmed seam" is a
  procedure, not a principle, and it is the one that stops test effort landing everywhere.
- **Tautological tests.** The assertion recomputes the expected value the way the code does,
  so it passes by construction. Easy to write and invisible once written.
- **Mock drift.** A boundary mock returns something the real dependency never would, so the
  test passes against behaviour that does not exist. This is a live hazard in
  `tdd-workflow`'s own advice to stub the Supabase client: the stub must take its shape from
  the generated `Database` types, not from what the test wants to see.
- **Vertical slicing and tracer bullets.** Against writing all tests then all code, with the
  reason given: bulk tests verify imagined behaviour.

It also says something `tdd-workflow` did not: **refactoring is not part of the loop**, it
belongs to review. That is the opposite of the usual red-green-refactor phrasing, and it is
deliberate.

## Dangling references, checked

- `SKILL.md` points at `tests.md` and `mocking.md`; both are here.
- It tells the agent to call the Skill tool with `codebase-design` for the seam and
  depth vocabulary. [[codebase-design]] was vendored alongside it, so that resolves.
- It names "the `code-review` skill" for the refactoring stage. There is no skill by that
  name here, but Claude Code ships `/code-review` as a built-in command, so the pointer
  lands on something real.
- It reads `GLOSSARY.md` and ADRs "if it exists". None of these repos have either. The
  instruction is conditional, so it is a no-op rather than a failure.

## Re-syncing

Re-clone with `scripts/fetch-repo.ps1`, copy `skills/engineering/tdd/{SKILL.md,tests.md,mocking.md}`
over these, keep this file and LICENSE.txt.
