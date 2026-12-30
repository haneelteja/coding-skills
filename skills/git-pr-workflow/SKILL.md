---
name: git-pr-workflow
description: Git and pull-request conventions for these repos - commit message format, when to push without asking, branch-to-main merge policy, PR descriptions, and the home-directory git repo hazard on this machine. Use before committing, pushing, opening a PR, or merging.
---

# Git and PR workflow

## Check which repo you are actually in - first, every time

`C:\Users\Haneel Teja` is itself a git repository. A project under
`Cursor Applications\<project>` that has no `.git` of its own therefore resolves to the
**home directory repo**, and `git add -A` there stages thousands of unrelated files.

Before the first git command in a session:

```bash
git rev-parse --show-toplevel
```

If that prints the home directory rather than the project, stop. Either the project needs
its own `git init`, or you are in the wrong directory. Never commit from a repo root you
did not expect, and never `git add -A` without having read `git status` first.

## Commit messages

Conventional commits, matching the existing history:

```
fix(web): cast contacts join result via unknown to satisfy strict TypeScript
feat(api): add escalation webhook for unhandled intents
chore: upgrade to Node 22 for native WebSocket
```

- Type and optional scope, then imperative mood, lowercase, no trailing period.
- Subject says *what changed*; the body says *why*, if it is not obvious.
- One logical change per commit. A commit that fixes a bug and reformats a file is two
  commits.
- If the commit contains a type cast, a suppression, or a workaround, say so in the message
  and say what would remove it.

End commit messages with:

```
Co-Authored-By: Claude Opus 5 <noreply@anthropic.com>
```

## Pushing

Default across repos: commit and push only when asked.

**Exception - repos where the user tests via deployment, not locally** (Echoline, TransCo,
and any repo whose README says deploys are triggered by push): push every commit to
`origin/main` immediately. An unpushed commit in those repos is invisible to the person
testing it, so holding it back is the unhelpful choice rather than the safe one.

Never force-push a shared branch. If history needs rewriting on a branch someone else may
have pulled, say so and let the user decide.

## Branches and merging

- Do not commit directly to `main` in repos that use PRs. Branch first:
  `fix/<short-description>`, `feat/<short-description>`.
- **Merge every green PR into `main`, without asking again.** Approval to open the PR is
  approval to merge it once CI is green - re-asking on each one is friction, not caution.
- Merge into `main` only. Do not merge feature branches into each other to "share" a change;
  rebase on `main` instead.
- Red CI is never merged, and never merged with an override. Fix the failure or revert.

## Pull request descriptions

Short and factual: what changed, why, and how it was verified. Skip the ceremony if the
diff is three lines.

```markdown
## What
One or two sentences.

## Why
The problem this solves, or the issue it closes.

## Verification
What you actually ran - the build, the test, the page you loaded on the preview URL.

🤖 Generated with [Claude Code](https://claude.com/claude-code)
```

"Verification" means a command that was run and its result, not an intention. If something
was not verified, say that instead of implying it was.

## Things that are never committed

`.env` and `.env.local`, credentials, service-role keys, `node_modules`, build output,
`.claude/settings.local.json`. If one is already tracked, removing it from the index is not
enough - the value is in the history and must be rotated.
