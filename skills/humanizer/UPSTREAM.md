# Upstream

`SKILL.md` vendored verbatim from [`blader/humanizer`](https://github.com/blader/humanizer)
@ `4440bf2` (main), copied 2026-12-31. MIT, Copyright (c) 2025 Siqi Chen — terms in
`LICENSE.txt`.

**`SKILL.md` is byte-identical to upstream.** `LICENSE.txt` and this file are additions:
the upstream skill directory carries no licence of its own, so the repo-root `LICENSE` was
copied in to satisfy MIT's notice requirement. Nothing in `SKILL.md` was changed.

Upstream version is `metadata.version: "5.0.2"` inside the frontmatter — spec-correct, and
worth copying as a pattern: `version` is not a valid top-level field.

## Re-syncing

```powershell
pwsh -File scripts/fetch-repo.ps1 -Url https://github.com/blader/humanizer
# then copy skills/humanizer/SKILL.md over this one, keeping LICENSE.txt and UPSTREAM.md
```

This copy does **not** track upstream. The repo also ships `tests/` and `agents/` that were
not copied — only the skill itself.
