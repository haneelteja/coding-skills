# Upstream

- Source:   https://github.com/garrytan/gstack
- Revision: main @ 9d99243
- Vendored: 2026-12-31
- Licence:  MIT, Copyright (c) 2026 Garry Tan (LICENSE.txt, the repo's own file)
- Path:     `careful/` (skill version 0.1.0, per its own frontmatter)

`SKILL.md`, `SKILL.md.tmpl` and all six files under `bin/` are byte-identical to upstream.
Only this file and LICENSE.txt were added. One of roughly seventy skills in that repo.

## Why `careful` and not `guard`

`/guard` was the skill originally asked for. It cannot be vendored: all five of its hooks
shell out to `careful/bin/check-careful.sh` or `freeze/bin/check-freeze.sh` through a
hardcoded `$HOME/.claude/skills/gstack/<name>/bin/...` path, so a copy of its directory
references files that are not in it. It is a thin combiner over two sibling skills.

`careful` is the half that carries the destructive-command guard, and its hooks reference
only its own script, so it stands alone. The other half, `freeze`, scopes edits to one
directory and was not taken.

## What it actually decides, measured here

`bin/check-careful.sh` was run against twelve payloads on this machine, both directly and
through the `~/.claude/skills/careful` symlink:

| Command | Verdict |
|---|---|
| `git add -A`, `git commit -q -F -`, `git push origin main` | allow |
| `git push --force origin main` | **deny** |
| `rm -rf /`, `rm -rf ~` | **deny** |
| `rm -rf <a temp clone>` | ask |
| `DELETE FROM orders`, `supabase db reset`, `docker system prune -af` | ask |
| `Remove-Item -Recurse -Force C:\Windows` (PowerShell tool) | ask |
| `Get-Service com.docker.service`, `ls -la` | allow |

Well calibrated for these repos. The force-push denial is the one that matters most, given
the standing rule in [[git-pr-workflow]] to push to `main` without asking.

Note the asymmetry: `rm -rf /` is denied outright while the PowerShell equivalent,
`Remove-Item -Recurse -Force C:\Windows`, only asks. The Bash path is more hardened than the
PowerShell path, and PowerShell is the primary shell on this machine.

## Safe to run

- **No network.** Nothing in its 2,438 lines reaches out. The `curl`, `base64` and
  `http` strings in it are patterns it *detects* - it flags base64-to-shell and `$IFS`
  word-splitting as obfuscation - not calls it makes.
- **No `eval`.** It classifies a string and prints a JSON decision.
- **Writes one thing:** an empty marker file per session id under a state root, written by
  `bin/careful-session.sh on`, which is how the per-session mode is recorded.

## Why the hook is not registered

**It costs about five seconds per invocation on this machine.** Measured over five runs of a
harmless `ls -la`: 6105, 5816, 5289, 4689 and 4814 ms, and 5265 ms for a complex pipeline.
As a `PreToolUse` hook on `Bash` and `PowerShell` that is five seconds added to *every*
shell command.

The cause is interpreter start-up, not the script. `bin/hook-extract.sh` parses the hook
payload by spawning `python3`, falling back to `node` then `bun`, and on this machine a bare
`python3 -c 1`, `node -e 1` or `bun -e 1` already costs 1.2 to 2.1 seconds. The script makes
more than one such call. On macOS or Linux this is a fraction of a second; here it is not.

That is consistent with what upstream itself promises. Its `docs/support-tiers.md` covers
Windows only for `./setup`, `/gstack-ship`, `/review` and `/browse`, and says in as many
words that "other skills, non-default shell settings and **speed** are not covered", and
that a Windows-only report which does not break install, startup or a core workflow "closes
as won't fix". `/careful` is not on the covered list.

So the skill is vendored and its script works correctly, but the hook is left unregistered.
To register it later, follow the pattern already in `~/.claude/settings.json` for
`impeccable` - a `[ ! -f "<path>" ] || bash "<path>"` guard so a missing file no-ops -
pointing at
`C:/Users/Haneel Teja/.claude/skills/careful/bin/check-careful.sh`, under `PreToolUse`
with matchers `Bash` and `PowerShell`. **Do not use the path in this skill's own
frontmatter**: it assumes upstream's nested `~/.claude/skills/gstack/careful/` layout, which
`sync-skills.ps1` does not produce.

## What was deliberately not installed

Upstream's intended install is
`git clone ... ~/.claude/skills/gstack && ./setup`, which would have:

- left a **self-updating git checkout** inside `~/.claude/skills`, tracking stable releases -
  the opposite of the pinned, single-source-of-truth arrangement every other skill here uses;
- linked eleven core skills plus `/gstack-upgrade`;
- written two hooks into `~/.claude/settings.json`, where the destructive check **defaults to
  refusing only outright wipes** rather than the graded checks measured above;
- wanted Bun 1.4.2 or newer. This machine has 1.3.13, installed by claude-mem, so an upgrade
  would touch that tool's runtime.

## Spec notes

Frontmatter carries `version`, `triggers` and `hooks`, none of which the Agent Skills spec
defines; `validate-skills.ps1` warns on all three. `hooks` in a `SKILL.md` is a gstack
convention - upstream's own setup script registers hooks in `settings.json` instead, which is
the mechanism Claude Code is known to honour.

## Re-syncing

Re-clone with `scripts/fetch-repo.ps1` and copy `careful/` over this directory, keeping this
file and LICENSE.txt. **Re-read `bin/` on any newer revision** - it is executable code that
would gate every shell command if the hook is ever registered.
