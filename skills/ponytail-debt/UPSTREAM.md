# Upstream

- Source:   https://github.com/DietrichGebert/ponytail
- Revision: c018488
- Vendored: 2026-12-31
- Licence:  MIT, Copyright (c) 2026 DietrichGebert (LICENSE.txt, the repo's own file)

`SKILL.md` is byte-identical to upstream. Only this file and LICENSE.txt were added.

Self-contained: it greps and reports, changes nothing, and needs no part of upstream's
plugin. It shells out to `git grep --no-index --exclude-standard`, so it needs git, which is
present.

It only finds what the `shortcut: <ceiling>, <upgrade path>` convention leaves behind, so it
reports an empty ledger until [[ponytail]] has actually been used on a repo. Pass another
marker word to scan for that instead, e.g. `/ponytail-debt TODO`.

Re-sync as for [[ponytail]].
