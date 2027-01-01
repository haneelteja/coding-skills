# Upstream

Derived from [`multica-ai/andrej-karpathy-skills`](https://github.com/multica-ai/andrej-karpathy-skills)
@ `2c60614` (main), scraped 2026-12-31. MIT, by forrestchang.

**This skill is not vendored in the sense the other twelve are.** They are byte-identical
copies with an upstream `LICENSE.txt` beside them. This one is a mix, and it carries no
`LICENSE.txt` because there is no licence file to carry: upstream declares MIT in its
`package.json` and plugin manifest, but the repository ships no `LICENSE`. The README
table marks it *partly upstream* for that reason.

## What came from upstream, exactly

Re-verified against upstream at `2c60614` on 2027-01-01:

| File | Relationship to upstream |
|---|---|
| `references/examples.md` | **Verbatim** copy of upstream `EXAMPLES.md`. All 522 lines are identical once the six-line attribution header is removed. Upstream is LF, so there is no line-ending caveat. |
| `SKILL.md` | Rewritten here, but 52 of its 124 lines match upstream's `skills/karpathy-guidelines/SKILL.md` line for line: the four principle headings, their one-line statements, and most bullets beneath them. Kept deliberately rather than paraphrased — the wording is the point. |
| `SKILL.md` § Anti-patterns | Also upstream's, from `EXAMPLES.md` § "Anti-Patterns Summary" rather than from upstream's `SKILL.md`. Two of its four rows are byte-identical; the other two differ only by an article (`for single discount calculation` → `for a single discount calculation`). |

`SKILL.md` also carries a `## Source` section saying much of this. That duplication is
known; if the two ever disagree, this file is the one that was checked against upstream.

## What was added here

Upstream's `SKILL.md` is 67 lines and stops after principle 4. Ours adds:

- A **worked-examples pointer** into `references/examples.md`, so 528 lines stay out of
  context until a principle has to be applied to a concrete case.
- The paragraph after the anti-pattern table, on complexity added before it is needed.
  The table above it is upstream's; this reading of it is not.
- A **Precedence** section. This matters more than it looks: without it, principle 1's
  "ask when uncertain" reads as licence to re-confirm settled workflow, which contradicts
  two standing preferences on this machine — merge every green PR to main without asking,
  and push every commit immediately in the deployment-tested repos.

## Also installed outside this repo

The same four principles were condensed into `~/.claude/CLAUDE.md` (38 lines) so they
apply even when the skill does not fire. That file is **not tracked here**, so a fresh
clone does not reproduce it. Upstream's own install route is a plugin
(`/plugin marketplace add forrestchang/andrej-karpathy-skills`); it also ships a Cursor
rule at `.cursor/rules/karpathy-guidelines.mdc`, which is not used here.

## Re-syncing

```powershell
pwsh -File scripts/fetch-repo.ps1 -Url https://github.com/multica-ai/andrej-karpathy-skills
```

Then, keeping this file and the attribution header at the top of `examples.md`:

- `references/examples.md` — replace the body with upstream `EXAMPLES.md` wholesale.
- `SKILL.md` — do **not** overwrite. Diff upstream's principles 1–4 against ours and
  carry over only genuine wording changes; everything after principle 4 is local.

This copy does not track upstream. Upstream is a `CLAUDE.md` project first and a skill
second, so its `CLAUDE.md`, `README.md`, `CURSOR.md` and `.cursor/` were read but not
copied.
