---
name: tdd-workflow
description: Test mechanics for this machine and these repos - what earns a test here, choosing and running a runner (node --test, Vitest), testing Next.js App Router code, stubbing Supabase calls, proving multi-tenant RLS isolation against the local stack, and what Playwright is actually installed. Use when adding a test runner to a project that has none, writing or fixing a test that touches Next.js, Supabase or tenant isolation, or deciding whether a change to money, auth, tenancy or parsing needs a test. For the red-green discipline itself - seams, what a good test is, mocking - use the `tdd` skill instead.
---

# Test-driven development

## Why this matters here specifically

These repos are tested by deploying them. A change goes to `main`, Vercel or Render builds
it, and the browser says whether it worked. That loop is minutes long, it costs a deploy per
attempt, and it only ever answers "did this one path work for me, signed in as me, just now".

A test suite is not bureaucracy on top of that loop. It is a replacement for it that answers
in seconds, covers the paths you are not clicking, and keeps answering after you have
forgotten the edge case existed. Everything below is in service of that: **move verification
off the deploy and onto the machine.**

This does not change the push-to-main workflow. It changes what you know before you push.

## What earns a test

Not a coverage percentage. A coverage target makes you write tests for getters to hit a
number, which is exactly the bloat `ponytail` and the global `CLAUDE.md` tell you to cut.

Write a test when the code has any of:

- **a branch** - an `if`, a ternary, a `switch`, an early return
- **a loop or a parser** - anything that walks input it did not create
- **money** - pricing, totals, currency, quantities, invoices
- **security or tenancy** - auth checks, RLS, anything that decides who sees what
- **a bug that reached production once** - see "Fixing a bug" below

Skip the test when the code is a straight pass-through: a component that renders props, a
re-export, a thin wrapper that adds no decision. A test there asserts that the language
works.

When in doubt, the question is not "is this covered" but **"if this silently broke, how
would I find out?"** If the honest answer is "a customer tells me", write the test.

## The loop

The red-green discipline lives in the [[tdd]] skill: agreeing seams before writing a test,
what a good test is, the anti-patterns, and the rule that refactoring belongs to review
rather than the loop. Read it there rather than twice.

One thing worth repeating because it is the step that gets skipped: **watch the first test
fail.** A test that has never failed has not been shown to test anything, and half of "my
tests pass" is a typo'd import or a `describe` with no body.

## Picking a runner

**Node 24 is installed and `node --test` works with nothing added.** Verified on this
machine: the runner passes, and `--experimental-test-coverage` prints a coverage table.

```bash
node --test                                  # every *.test.{js,mjs,ts} it finds
node --test --watch                          # re-run on save
node --test --experimental-test-coverage     # coverage table
```

Use it for plain TypeScript or JavaScript: parsers, pricing, formatters, Fastify route
handlers, anything that does not need a DOM or a bundler. Zero install, zero config, no
dependency to keep current.

Reach for **Vitest** when the test needs the project's bundler resolution - path aliases
like `@/lib/...`, `.tsx` components, anything importing from a Next.js app. Trying to make
`node --test` resolve a Next alias graph is work that Vitest has already done.

```bash
npm i -D vitest
npx vitest           # watch mode by default
npx vitest run       # once, for CI
```

Do not add both to one package. Do not add a runner to a project that has no test worth
writing yet - add it with the first real test, in the same commit.

## Testing Next.js App Router code

Test the **functions**, not the framework.

- A server action or route handler is an exported async function. Import it and call it.
  You do not need a running server to test what it returns.
- Pull the decision out of the component. A component that computes a total inline is
  untestable without a DOM; the same total in `lib/pricing.ts` is three lines of test.
- Do not test that Next renders, routes, or revalidates. That is Next's own suite.

If a thing is only testable by rendering it, that is usually the design telling you the
logic is in the wrong place.

## Supabase, without a local stack

**`supabase start` works on this machine**, verified end to end on 2026-12-31: twelve
containers, PostgreSQL 17.12 answering, the REST API returning 200. One caveat - Docker
Desktop's `com.docker.service` is `StartType: Manual` and does not start on its own, so
after a reboot the daemon is dead until it is started with admin rights. The whole stack
costs roughly 3 GB of commit on top of an idle VM, which is affordable but not free on a
15.7 GB machine.

Two approaches, and the right one depends on what you are testing:

**Testing your logic, not Supabase** - the common case. Keep the query in a thin function,
pass the client in, and hand it a stub in the test:

```ts
// lib/orders.ts
export async function openOrdersFor(db: SupabaseClient<Database>, tenantId: string) {
  const { data, error } = await db.from('orders')
    .select('id, total_cents').eq('tenant_id', tenantId).eq('status', 'open');
  if (error) throw error;
  return data;
}
```

Now the test supplies a fake `db` and asserts on what the function does with the rows -
the totals, the grouping, the empty case, the error path. No network, milliseconds.

**Testing RLS itself** - stubs cannot do this, because RLS is enforced by Postgres, not by
your code. This needs a real database, so use the local stack: `supabase start`, then point
the test at the printed `API_URL` and `PUBLISHABLE_KEY`. It is disposable, it costs nothing,
and `supabase db reset` gives every run a clean slate.

If the local stack is genuinely unavailable, the fallback is a **separate Supabase project
kept for tests** - never the production one - with its credentials in `.env.test`
(git-ignored, like every other env file; see `git-pr-workflow`).

To cut the footprint, `supabase start -x studio,imgproxy,realtime,vector` skips what an RLS
test does not need. `vector` is only the log shipper, and it flaps on this machine without
affecting the database.

## Proving tenant isolation

For a multi-tenant app this is the highest-value test in the repo, because an RLS failure
is **silent**: no error, no 500, just another tenant's rows in the response. Nothing in the
type system or the build catches it, and the deploy-and-click loop will not either, because
you are signed in as one tenant.

The shape that catches it:

1. Seed two tenants, A and B, each with a row.
2. Get a client authenticated **as a user of tenant A** - an anon-key client with that
   user's session, never the service-role key.
3. Query the table unfiltered.
4. Assert tenant A's row is present **and tenant B's row is absent**.

Step 4 is the whole test. Asserting only that A sees its own row passes even when RLS is
switched off entirely.

Run the same test for insert, update and delete, not just select. A policy that reads
correctly and writes to anyone is a common and expensive mistake.

> The service-role key bypasses RLS by design. A test that uses it proves nothing about
> policies. If a test needs that key, it is not an RLS test.

## End-to-end

**Python Playwright is installed and working** (verified today, with Chromium). The
`webapp-testing` skill covers driving it - launching the app, clicking, reading console
output, screenshots.

**Node `@playwright/test` is not installed.** If a project genuinely needs E2E specs
committed alongside its code, that is `npm i -D @playwright/test` plus
`npx playwright install chromium` in that project - a real decision, not an assumption.
Until then, use the Python toolkit for exploratory checks and keep the committed suite at
the unit and integration level.

Keep E2E small either way. A handful covering the paths that earn money - sign-up, checkout,
the main flow. They are slow and they break for reasons unrelated to your change; a large
E2E suite gets muted, and a muted suite is worse than none.

## Fixing a bug

The order is not optional:

1. **Write a test that reproduces it and watch it fail.** If you cannot reproduce it, you
   do not yet know what the bug is, and a fix is a guess.
2. Fix it.
3. Watch the same test pass.
4. Commit the test with the fix, in the same commit. Separated, the test gets dropped.

This is the single highest-return habit here, because it is the only thing that stops the
same bug coming back after a refactor six months from now. The test is the bug report, in a
form that runs.

## Anti-patterns

[[tdd]] carries the general list - implementation-coupled, tautological, mock drift,
horizontal slicing. These are the ones that bite in a Next.js and Supabase codebase
specifically:

- **One test with twenty assertions.** The first failure hides the rest. One behaviour per
  test, named for the behaviour.
- **Snapshot tests of whole components.** They fail on every cosmetic change and get
  re-recorded without being read, which trains you to ignore red.
- **Chasing a coverage number.** See "What earns a test".
- **Tests that need network, time of day, or each other's leftovers.** A suite that fails
  intermittently is a suite that gets ignored. The local Supabase stack makes this easy to
  get wrong: without `supabase db reset` between runs, one test's rows become the next
  test's fixtures.
