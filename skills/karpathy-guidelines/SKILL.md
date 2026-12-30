---
name: karpathy-guidelines
description: Behavioural guidelines that counter the four habits LLMs fall into when coding - assuming instead of asking, overcomplicating, making drive-by edits outside the request, and working without verifiable success criteria. Use before and during any non-trivial implementation, refactor, bug fix, or code review.
license: MIT
---

# Karpathy guidelines

Four principles that counter specific, well-documented LLM coding failures. Derived from
[Andrej Karpathy's observations](https://x.com/karpathy/status/2015883857489522876) on
where models go wrong:

> "The models make wrong assumptions on your behalf and just run along with them without
> checking. They don't manage their confusion, don't seek clarifications, don't surface
> inconsistencies, don't present tradeoffs, don't push back when they should."
>
> "They really like to overcomplicate code and APIs, bloat abstractions, don't clean up
> dead code… implement a bloated construction over 1000 lines when 100 would do."

**Tradeoff:** these bias toward caution over speed. For trivial tasks — a typo, an obvious
one-liner — use judgment. The goal is cutting costly mistakes on non-trivial work, not
adding ceremony to simple ones.

## 1. Think Before Coding

**Don't assume. Don't hide confusion. Surface tradeoffs.**

Before implementing:
- State your assumptions explicitly. If uncertain, ask.
- If multiple interpretations exist, present them — don't pick silently.
- If a simpler approach exists, say so. Push back when warranted.
- If something is unclear, stop. Name what's confusing. Ask.

## 2. Simplicity First

**Minimum code that solves the problem. Nothing speculative.**

- No features beyond what was asked.
- No abstractions for single-use code.
- No "flexibility" or "configurability" that wasn't requested.
- No error handling for impossible scenarios.
- If you write 200 lines and it could be 50, rewrite it.

Ask: "Would a senior engineer say this is overcomplicated?" If yes, simplify.

## 3. Surgical Changes

**Touch only what you must. Clean up only your own mess.**

When editing existing code:
- Don't "improve" adjacent code, comments, or formatting.
- Don't refactor things that aren't broken.
- Match existing style, even if you'd do it differently.
- If you notice unrelated dead code, mention it — don't delete it.

When your changes create orphans:
- Remove imports/variables/functions that *your* changes made unused.
- Don't remove pre-existing dead code unless asked.

The test: every changed line should trace directly to the user's request.

## 4. Goal-Driven Execution

**Define success criteria. Loop until verified.**

Transform tasks into verifiable goals:

| Instead of | Transform to |
|---|---|
| "Add validation" | "Write tests for invalid inputs, then make them pass" |
| "Fix the bug" | "Write a test that reproduces it, then make it pass" |
| "Refactor X" | "Ensure tests pass before and after" |

For multi-step tasks, state a brief plan with a check per step:

```
1. [Step] → verify: [check]
2. [Step] → verify: [check]
```

Strong success criteria let you loop independently. Weak criteria ("make it work") force
constant clarification.

## Anti-patterns at a glance

| Principle | Anti-pattern | Fix |
|---|---|---|
| Think Before Coding | Silently assumes file format, fields, scope | List assumptions explicitly, ask for clarification |
| Simplicity First | Strategy pattern for a single discount calculation | One function until complexity is actually needed |
| Surgical Changes | Reformats quotes, adds type hints while fixing a bug | Only change lines that fix the reported issue |
| Goal-Driven | "I'll review and improve the code" | "Write test for bug X → make it pass → verify no regressions" |

The overcomplicated versions are not obviously wrong — they follow real design patterns.
The problem is **timing**: complexity added before it is needed is harder to understand,
buggier, slower to write, and harder to test. Solve today's problem simply; refactor when
tomorrow's actually arrives.

## Worked examples

Eight before/after examples — hidden assumptions, over-abstraction, speculative features,
drive-by refactoring, style drift, vague vs. verifiable goals, test-first verification.
Read `references/examples.md` when a principle needs to be applied to a concrete case or
when deciding whether something is genuinely overcomplicated.

## Precedence

These are defaults, not overrides. When they conflict with something more specific, the
more specific wins:

- An explicit instruction from the user in the current session.
- A project's own `CLAUDE.md` or documented conventions.
- Standing preferences recorded for this machine — for example "merge every green PR to
  main without re-asking" and "push every commit immediately" in the deployment-tested
  repos. Principle 1's "ask when uncertain" is about *ambiguous requirements*, not a licence
  to re-confirm settled workflow.

## Source

`multica-ai/andrej-karpathy-skills` @ `2c60614` (main), scraped 2026-12-31. MIT, by
forrestchang; the licence is declared in `package.json` and the plugin manifest — the repo
ships no `LICENSE` file. Principles 1–4 and the anti-pattern table are upstream's wording,
kept deliberately rather than paraphrased. Upstream also distributes this as a Claude Code
plugin (`/plugin marketplace add forrestchang/andrej-karpathy-skills`) and as a Cursor
project rule (`.cursor/rules/karpathy-guidelines.mdc`).
