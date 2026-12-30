# Upstream

Vendored verbatim from [`anthropics/skills`](https://github.com/anthropics/skills) @
`719bc4d` (main), copied 2026-12-31. Apache 2.0 — full terms in `LICENSE.txt`.

**Unmodified.** `SKILL.md` and every bundled file are byte-identical to upstream. This
file is the only addition. Keep it that way: edits here would have to be declared as
modifications under Apache 2.0 §4(b), and would make re-syncing a merge instead of a copy.

## Re-syncing

```powershell
pwsh -File scripts/fetch-repo.ps1 -Url https://github.com/anthropics/skills
# then copy skills/frontend-design over this directory, keeping UPSTREAM.md
```

This copy does **not** track upstream. Anything fixed or added there after `719bc4d` is
absent here until someone re-copies it. That is the cost of vendoring; the alternative is
`/plugin marketplace add anthropics/skills`, which stays current.
