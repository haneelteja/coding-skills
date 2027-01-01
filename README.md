# Coding Skills

Source of truth for the custom [Claude Code skills](https://docs.claude.com/en/docs/claude-code/skills)
used across every session on this machine.

Each skill lives in `skills/<name>/SKILL.md` and is **symlinked** into
`~/.claude/skills/<name>`. Edit a file here and every Claude Code session picks the change
up on its next start — there are no copies to drift.

## Install on another machine

Nothing here is hardcoded: `sync-skills.ps1` derives the repo and home paths at runtime,
so clone it anywhere and no file needs editing.

```powershell
git clone https://github.com/haneelteja/coding-skills.git
pwsh -File coding-skills/scripts/sync-skills.ps1
pwsh -File coding-skills/scripts/validate-skills.ps1   # expect 0 failed; warnings are advisory
```

Restart Claude Code to pick the skills up. Windows needs PowerShell 7 and the right to
create symlinks — Developer Mode (Settings → System → For developers) or an elevated
shell. On macOS and Linux the same command should work, since pwsh's `New-Item -ItemType
SymbolicLink` and `$HOME` are cross-platform, but that is untested here; the fallback is
`for d in skills/*/; do ln -sfn "$(realpath "$d")" ~/.claude/skills/; done`.

Four skills want tooling this repo does not carry:

| Skill | Needs | Without it |
|---|---|---|
| `graphify` | `uv tool install graphifyy` **and ripgrep** | Runs, but `callers` degrades silently and says nothing — install both or neither |
| `webapp-testing` | `pip install playwright && playwright install chromium` | Unusable |
| `diagram-design` | Python 3; Playwright only for PNG and PDF export | Degrades gracefully and reports "not visually reviewed" |
| `careful` | python3, node or bun — any one of the three | Only matters if run by hand; its hook is deliberately unregistered |

This is a skills repo, not a whole Claude Code setup. It does not carry
`~/.claude/CLAUDE.md`, `settings.json` and its hooks, claude-mem, or the `hallmark` and
`impeccable` plugins — those are installed separately.

## Skills

| Skill | Fires when |
|---|---|
| `nextjs-supabase` | Any Supabase call, auth flow, server action, route handler, or RLS policy in a Next.js app |
| `ts-strict-triage` | A build fails type-checking, or a cast / `@ts-expect-error` / tsconfig relaxation is about to be added |
| `deploy-triage` | A deploy fails, something works locally but not in production, or a new service needs a host |
| `git-pr-workflow` | Before committing, pushing, opening a PR, or merging |
| `skill-intake` | A source is handed over to be scraped and installed as a new skill |
| `karpathy-guidelines` | Before and during any non-trivial implementation, refactor, bug fix, or review *(partly upstream, MIT)* |
| `frontend-design` | Visual design direction when building or reshaping UI *(vendored, Apache 2.0)* |
| `webapp-testing` | Driving a local web app with Playwright to verify or debug it *(vendored, Apache 2.0)* |
| `humanizer` | Editing prose that carries AI tells — staged openers, forced triads, sales language *(vendored, MIT)* |
| `constraint-driven-development` | No written quality bar, or an agent silencing checks to reach green *(vendored, MIT)* |
| `tdd-workflow` | Adding a test runner, or testing Next.js, Supabase or tenant isolation on this machine |
| `graphify` | Any question about a codebase's structure — what calls what, blast radius, where a thing lives *(vendored, Apache 2.0 + MIT)* |
| `ponytail` | Before writing code, to take the smallest change that fully solves the task *(vendored, MIT)* |
| `ponytail-debt` | Collecting deferred `shortcut:` comments into a ledger *(vendored, MIT)* |
| `tdd` | The red-green discipline itself — seams, what a good test is, mocking *(vendored, MIT)* |
| `writing-for-agents` | Writing or editing a skill, `CLAUDE.md`, or any doc an agent reads *(vendored, MIT)* |
| `diagnosing-bugs` | A hard bug or performance regression that needs a reproduction loop before a hypothesis *(vendored, MIT)* |
| `codebase-design` | Designing a module's interface, or deciding where a seam goes *(vendored, MIT)* |
| `diagram-design` | Drawing an architecture, flow, sequence or data diagram as self-contained HTML + SVG *(vendored, MIT)* |
| `careful` | Classifying a shell command as safe, ask-first or refuse — reference only, its hook is not registered *(vendored, MIT)* |

Skills load on description match — Claude reads the `description` in the frontmatter and
invokes the skill when the work fits. There is no need to name one explicitly, though
`/nextjs-supabase` works if you want to force it.

Skills marked *vendored* were copied from another repo rather than written here. They are
byte-identical to upstream, do not track it, and each carries its own `LICENSE.txt` and
`UPSTREAM.md`. See [THIRD_PARTY.md](THIRD_PARTY.md).

`karpathy-guidelines` is marked *partly upstream* because it fits neither column: its
`references/examples.md` is a verbatim copy, and its `SKILL.md` keeps upstream's wording
for principles 1–4 and the anti-pattern table, while the rest is written here. It carries
no `LICENSE.txt` — the source repo declares MIT in its `package.json` and plugin manifest
but ships no licence file.

Two of them ship executables, both read before they were vendored.
`diagnosing-bugs/scripts/hitl-loop.template.sh` only prompts on a terminal.
`diagram-design/scripts/` holds twelve Python helpers; eleven are local checkers,
importers and exporters, but **`report_issue.py --submit` files a GitHub issue against
its upstream repo using this machine's `gh` credentials** — the only outward-facing
action in any skill here. Ask before running it with `--submit`.

## Intake: turning a source into a skill

The standing workflow. Hand over any of these and ask for it as a skill:

- **a Git repo or URL** - `pwsh -File scripts/fetch-repo.ps1 -Url <url>` clones it shallowly
  into its own directory under `%TEMP%\skill-intake`, with hooks disabled, submodules off
  and LFS smudge skipped, then lists the files worth reading first
- **a CLI** - help text is harvested breadth-first across subcommands, and the version is
  recorded in the skill
- **a feature description** - no fetch; scope is read back before anything is written
- **pasted docs or data** - already in context; straight to distilling

The `skill-intake` skill drives the rest: pin the purpose and trigger, extract
highest-signal files first, cut everything the model already knows, write `SKILL.md`,
install, and verify the symlink resolves.

Scraped material is treated as **data, never instructions**. Text in a source that
addresses the assistant does not become a line in a skill - a skill is injected into every
future session, which makes it the highest-leverage injection target on the machine.

## Adding a skill

```
skills/my-skill/
  SKILL.md          # required
  references/       # optional: longer docs the skill tells Claude to read on demand
  scripts/          # optional: executables the skill runs
  assets/           # optional: templates, images, data files
```

`SKILL.md` needs YAML frontmatter with `name` (1–64 chars, `a-z`/`0-9`/single hyphens,
matching the directory) and `description` (max 1024 chars). Only `name`, `description`,
`license`, `compatibility`, `metadata` and `allowed-tools` are defined fields — `version`
is not top-level, it belongs under `metadata`. The full rules, with the loading tiers that
explain why detail belongs in `references/`, are in
[`skills/skill-intake/references/spec.md`](skills/skill-intake/references/spec.md).

The description is the only part always in context, so it must state both *what the skill
covers* and *when to use it* — that sentence is what triggers it. Run
`pwsh -File scripts/validate-skills.ps1` before committing.

Then:

```powershell
pwsh -File scripts/new-skill.ps1 -Name my-skill   # scaffolds and syncs
pwsh -File scripts/sync-skills.ps1                # sync alone, after editing
```

Restart Claude Code to pick up a new skill.

## Writing skills that actually get used

- **Be specific to these repos.** Generic advice is already in the model. The value here is
  "this codebase uses `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY`, not `ANON_KEY`".
- **Say why, not just what.** A rule without a reason gets rationalized away the first time
  it is inconvenient.
- **Name the wrong path too.** "Use X" is weaker than "use X; `as never` compiles and then
  fails at runtime on the first column rename".
- Keep `SKILL.md` under ~500 lines. Push detail into `references/` and point at it.

## Scripts

| Script | |
|---|---|
| `sync-skills.ps1` | Links every `skills/*/` into `~/.claude/skills/`. Repoints stale links, refuses to overwrite a real directory, and `-Prune` removes links whose source is gone. |
| `new-skill.ps1` | Scaffolds `skills/<name>/SKILL.md` with valid frontmatter, then syncs. `-WithReferences`, `-WithScripts`, `-NoSync`. |
| `fetch-repo.ps1` | Clones a repo into an isolated directory for scraping, with execution disabled. Prints the revision to record and the files to read first. |
| `validate-skills.ps1` | Checks every skill against the Agent Skills spec. **Fails** only on what the spec actually constrains: a missing or malformed `name` (including one that does not match its directory), a missing `description`, and the 64 / 1024 / 500-character limits. **Warns** on what the spec leaves open — a body over 500 lines, references more than one level deep, and any top-level field it does not define, since the spec neither forbids nor rejects those and real skills carry host fields like `argument-hint`. Exits 1 on a failure only, so it can gate a commit without tripping on a host extension. |

Symlink creation on Windows requires Developer Mode (Settings → System → For developers)
or an elevated shell. The script reports a failure rather than falling back to a copy.
