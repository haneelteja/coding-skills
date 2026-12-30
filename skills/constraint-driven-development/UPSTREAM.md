# Upstream

Vendored verbatim from [`addyosmani/agent-skills`](https://github.com/addyosmani/agent-skills)
@ `abeb209` (main), copied 2026-12-31. MIT, Copyright (c) 2025 Addy Osmani — terms in
`LICENSE.txt`.

**`SKILL.md`, `references/floor-guard.md` and `scripts/quality-gate.mjs` are byte-identical
to upstream.** `LICENSE.txt` and this file are additions: the upstream skill directory
carries no licence of its own, so the repo-root `LICENSE` was copied in to satisfy MIT's
notice requirement.

## One known rough edge

Its `## See Also` section points at six sibling skills from the same pack —
`interview-me`, `code-review-and-quality`, `ci-cd-and-automation`,
`test-driven-development`, `security-and-hardening`, `performance-optimization`. **None of
them are installed here.** Those pointers dangle; the skill stands on its own without them.
The other 25 skills in that repo were left out deliberately, because most duplicate
something already installed and near-duplicate descriptions make skill selection less
reliable.

## Re-syncing

```powershell
pwsh -File scripts/fetch-repo.ps1 -Url https://github.com/addyosmani/agent-skills
# then copy skills/constraint-driven-development over this directory,
# keeping LICENSE.txt and UPSTREAM.md
```

This copy does **not** track upstream.
