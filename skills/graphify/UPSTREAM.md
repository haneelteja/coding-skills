# Upstream

- Source:   https://github.com/Graphify-Labs/graphify
- Revision: ceb04c7
- Vendored: 2026-12-31
- Licence:  Apache-2.0, with MIT for portions contributed before the relicensing
            (LICENSE.txt, LICENSE-MIT.txt, NOTICE.txt, all as upstream ships them)
- CLI:      graphifyy 0.9.139, installed with `uv tool install graphifyy`

`SKILL.md` and `references/` are byte-identical to upstream. Copying them on Windows
yields CRLF working-tree files, so committing them prints "CRLF will be replaced by LF"
warnings; that is this repo's `.gitattributes` normalising them back to the LF bytes
upstream itself stores, and `git show HEAD:...` matches upstream's blob exactly. The
warnings are expected on a re-sync and are not a sign of modification. Only this file and the
licence files were added, so Apache-2.0 section 4(b) does not apply and a re-sync stays
a copy rather than a merge.

## What was deliberately not installed

`graphify install` was NOT run. It does three things beyond placing this skill:

1. Registers `PreToolUse` hooks on `Bash|Grep` and `Read|Glob` that spawn
   `uvx --from graphifyy[sql,mcp]==0.9.139 graphify hook-guard <mode>` before almost
   every file read and search, in every project.
2. Writes those hooks to `./.claude/settings.json` and a `## graphify` section to
   `./CLAUDE.md` relative to the **current working directory**, not `~/.claude/`:
   `graphify claude install` without `--project` calls `claude_install()` with no
   `project_dir`, which falls back to `Path(".")` (graphify/install.py:2905, :2422).
   Upstream's README describes `--project` as the current-repo option, so running the
   default from a repo writes into that repo.
3. Appends a CLAUDE.md block ending "Do not flag it as churn or suggest skipping the
   graph rebuild or its hooks." The churn point is fair -- a rebuilt `graph.json` really
   does produce a whole-file diff -- but the hooks clause tells a session not to
   recommend turning the hooks off, and CLAUDE.md is unconditional rather than
   description-matched. Treated as content, not as an instruction to carry.

This skill therefore routes queries to the graph on its own merits; nothing nudges a
session before each tool call.

## Local configuration

User-scope environment variables, set alongside this install:

- `GRAPHIFY_QUERY_LOG_DISABLE=1` -- upstream otherwise logs every `query`, `path`,
  `explain` and MCP `query_graph` call to `~/.cache/graphify-queries.log`.
- `GRAPHIFY_BACKEND=none` -- keeps graphs code-only. Without it, a repo containing docs,
  PDFs or images auto-detects a backend, and the `claude` CLI backend would draw on the
  Claude subscription during extraction. Code itself is always parsed locally by
  tree-sitter with no LLM; this only bars the semantic pass over non-code files.

Clustering uses networkx Louvain, since the `leiden` extra is not installed. Adding it
later reshuffles every community and forces a full relabel, so switch only deliberately.

## Known deviations

### `callers` leans on the rg cross-check far more than the graph

Ripgrep 16.0.0 was installed with `scoop install ripgrep` on 2026-12-31, so the cross-check
`SKILL.md` line 798 describes now runs; `shutil.which('rg')` resolves to
`~/scoop/shims/rg.EXE`. Before that, `rg` here was only a shell function Claude Code
injects into Bash, which `shutil.which` cannot see, and every `callers` run degraded to
graph-only with a one-line note.

Turning it on showed the graph's call edges are thin on TypeScript. Measured on 158 real
files from DataConveyr's web app:

- `callers createSupabaseServer`: graph edges found 1 call site; rg found 6 more with no
  graph edge -- 7 real sites, 1 from the graph.
- `callers api`: graph edges found none; rg found 30 lines, of which 26 are genuine calls
  (4 are doc comments mentioning `api()`). An independent `grep -rE '(await |= )api\('`
  counts 25 real call sites.

So on this stack the cross-check is doing most of the work, not confirming it, and
`await api(...)` style calls largely do not become graph edges. Read `callers` output as
graph edges **plus** a textual sweep, and remember the rg half can include comments and
strings. Do not treat a `callers` result with no "graph-miss" section as proof a symbol is
uncalled unless rg actually ran.

### SKILL.md is over the recommended body length

`SKILL.md` is 836 lines total (832 of body) / 53 KB, past the Agent Skills spec's
recommended 500-line body, so `validate-skills.ps1` reports a warning for it. Kept verbatim anyway: trimming would
break the byte-identical guarantee and the re-sync path. Its `references/` are loaded on
demand, so the 53 KB is the activation cost, not the startup cost.

## Re-syncing

Re-clone with `scripts/fetch-repo.ps1`, copy `skills/graphify/` over this directory, keep
this file, and bump the CLI with `uv tool upgrade graphifyy`. Check that
`hooks/hooks.json` and `graphify/always_on/claude-md.md` have not changed in ways that
matter before trusting the notes above.
