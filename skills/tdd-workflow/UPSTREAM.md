# Provenance

Written for this repo. **Not vendored**, unlike the third-party skills alongside it.

## Where the idea came from

The gap was identified from `WorldFlowAI/everything-claude-code` @ `432485b`
(2026-01-23), which ships a `tdd-workflow` skill, a `tdd-guide` agent and a `/tdd`
command. Reading it showed that this repo had no TDD skill at all, while
`karpathy-guidelines` principle 4 and `ponytail` both assume one exists.

Credit for raising the subject goes there. **None of its text is reproduced here.**

## Why it was not vendored

That repo's README claims MIT, but **the repository contains no LICENSE file**. Every
third-party skill in this repo carries its upstream licence as `LICENSE.txt`, which is
not possible against a licence that does not exist in the source. Copying the file
byte-identically - the approach used for `frontend-design`, `humanizer`, `ponytail` and
the rest - was therefore off the table.

Other reasons the upstream version was unsuitable, recorded so this is not re-litigated:

- Its `hooks/hooks.json` hard-blocks `npm run dev` unless `$TMUX` is set. **tmux does not
  exist on Windows**, so that hook blocks every dev server on this machine with no
  available workaround.
- Another hook blocks writing any `.md` file except README / CLAUDE / AGENTS /
  CONTRIBUTING. `SKILL.md` matches the block and not the exemption, so **this repo could
  not be edited** with that hook installed.
- Its README's install commands all point at a different GitHub account
  (`affaan-m/...`, 7 occurrences) than the repo they appear in (`WorldFlowAI/...`).
- Three of its eleven skills have no YAML frontmatter, so they are not loadable and would
  fail `scripts/validate-skills.ps1`.

## Where this version deliberately differs

- **No coverage target.** Upstream mandates 80%+. That contradicts `ponytail` and the
  global `CLAUDE.md` simplicity principle, both of which are already installed. This
  version uses ponytail's trigger list - a branch, a loop, a parser, money, security -
  to decide what earns a test.
- **Grounded in this machine's verified state**, checked on 2026-12-31:
  - `node --test` passes and `--experimental-test-coverage` prints a table (Node 24.13.0).
  - Docker Desktop's daemon failed to start, so the skill first shipped assuming no local
    Supabase stack. **Fixed later the same day**: the blocker was `com.docker.service`
    being stopped, and `supabase start` is now verified working (12 containers,
    PostgreSQL 17.12, REST 200). The Supabase section was corrected accordingly. See
    the `project-docker-desktop` memory - the service is still `Manual`, so it needs an
    elevated start after each reboot.
  - Python Playwright is installed with Chromium; Node `@playwright/test` is not.
- **Adds multi-tenant RLS isolation**, which upstream does not cover, because a silent
  cross-tenant leak is the costliest failure mode in a multi-tenant Supabase app and
  neither the type system nor a deploy-and-click loop detects it.

Re-check the machine facts before trusting them indefinitely; Docker in particular is a
fixable condition.
