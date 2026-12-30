---
name: deploy-triage
description: Deploying and debugging on Vercel, Render, and Supabase - which host to put a service on, environment variable parity, build-vs-runtime failures, Node version pinning, connection pooling, cold starts and keep-alive. Use when a deploy fails, when it works locally but not in production, when adding an env var, or when choosing where a new service should run.
---

# Deploy and debug: Vercel / Render / Supabase

## Where does this service go

| Workload | Host | Why |
|---|---|---|
| Next.js web app | Vercel | first-class; preview URLs per branch |
| HTTP API, short requests | Vercel Functions | Fluid Compute reuses instances, so cold starts are rare |
| Long-running worker, queue consumer, websocket server, anything with a process that must stay up | Render | functions are request-scoped; a background loop does not survive |
| Cron | the host's scheduler if the plan includes it, otherwise cron-job.org hitting an authenticated endpoint | an external pinger is fine and is what Echoline uses |
| Postgres, auth, storage | Supabase | Vercel Postgres and Vercel KV no longer exist; marketplace or Supabase |

Two things that are commonly out of date: **Edge Functions are not the recommended
default on Vercel** - Fluid Compute runs full Node.js in the same regions at the same
price, with none of the Web-API-only compatibility problems. And the default function
timeout is now 300s, so "it has to be Render because it takes 90 seconds" is no longer
automatically true.

## First move when a deploy fails

Read the build log, top to bottom, before changing anything. The first error is the real
one; everything after it is fallout. Specifically distinguish:

- **Build-time failure** - type error, missing dependency, missing build-time env var. The
  deploy never produced an artifact. Reproduce locally with the real build command
  (`npm run build`, not `dev`) - `dev` does not type-check the way the build does.
- **Runtime failure** - the build succeeded and the app 500s. Build logs are clean and
  useless here; you need runtime logs (`vercel logs <url>`, or Render's Logs tab).

If `vercel` CLI is not installed, `npm i -g vercel` is worth it - `vercel env pull`,
`vercel logs`, and `vercel deploy` make this loop much shorter than the dashboard.

## Environment variables: the failure modes

1. **Set locally, never set on the host.** The most common cause of "works on my machine".
   Keep `.env.example` current in the same commit that adds a variable, then add it on the
   host before merging.
2. **Set on the host, but in the wrong environment.** Vercel scopes variables to
   Production / Preview / Development separately. A preview deploy failing while production
   is fine is almost always this.
3. **`NEXT_PUBLIC_*` changed but not rebuilt.** These are inlined into the bundle at build
   time. Changing the value and redeploying the *same build* changes nothing - you must
   trigger a new build.
4. **Trailing whitespace or quotes** pasted into the dashboard. A URL with a trailing
   newline produces a DNS error that looks nothing like its cause.
5. **Secret in the wrong tier.** Anything in `NEXT_PUBLIC_` is public, permanently, the
   moment it ships. A service-role key there is a breach, not a bug.

`vercel env pull .env.local` to sync down; never commit the result.

## Node version

Pin it, in the repo, not only in the dashboard: `.node-version` (Render, Vercel) or
`engines.node` in `package.json`. An unpinned project silently follows the host's default
and breaks on their upgrade schedule rather than yours.

Pin *up* when you need a runtime feature - native `WebSocket` (used by Supabase Realtime)
needs Node 22+, which is exactly why these repos moved off 20. Pin *down* only with a
comment explaining what breaks above it.

## Supabase connections from serverless

Use the **transaction pooler** (port `6543`) for anything serverless. Direct connections on
`5432` are a fixed, small pool; a few concurrent function instances exhaust it and you get
"remaining connection slots are reserved" under load you'd never consider load.

Migrations and anything using prepared statements or `LISTEN/NOTIFY` need the **direct**
connection - the transaction pooler does not support them. It is normal to have both URLs
configured for different jobs.

## Render cold starts

Free-tier web services spin down after about 15 minutes idle, and the next request pays a
cold start of tens of seconds. Two honest options: pay for an always-on instance, or ping
it on a schedule from cron-job.org. The keep-alive ping should hit a cheap health endpoint,
not a route that touches the database.

Also: a suspended Render service is not a deleted one. Check whether the service still
exists under a different account before rebuilding it from scratch.

## Verify before reporting done

A deploy is not finished because the dashboard says Ready. Load the actual changed page or
endpoint on the deployed URL and confirm the new behavior. For anything user-visible,
check a preview deploy before promoting. If a previous deploy is known good and the new one
is broken, roll back first and debug second - rolling back is cheap and instant.
