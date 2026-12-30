---
name: nextjs-supabase
description: Conventions for Next.js App Router + Supabase projects - client creation (server/browser/admin), auth and session refresh, RLS, generated database types, and environment variable handling. Use when adding or debugging any Supabase call, auth flow, server action, route handler, or RLS policy in a Next.js app.
---

# Next.js App Router + Supabase

House conventions, derived from DataConveyr, TransCo, and Alphabot. Follow these before
inventing a new pattern; if a repo already differs, match the repo and note the divergence.

## Three clients, three jobs

Never create a Supabase client inline. Each app has exactly these three, and the choice is
determined by *where the code runs*, not by convenience.

| Where | Factory | Key | Auth context |
|---|---|---|---|
| Server Components, Server Actions, Route Handlers | `createSupabaseServer()` in `lib/supabase/server.ts` | publishable (anon) | the request's user, via cookies |
| Client Components | `createSupabaseBrowser()` in `lib/supabase/client.ts` | publishable (anon) | the user, via browser storage |
| Backend services, jobs, webhooks | an explicit admin client | **service role** | none - bypasses RLS |

Rules:
- `lib/supabase/server.ts` starts with `import 'server-only';`. This is what makes a
  service-role leak into the bundle a build error instead of a security incident.
- The service-role key never appears in a file under `app/` and never in a variable
  prefixed `NEXT_PUBLIC_`. If you need privileged work from the web app, call the API
  service; do not reach for the service role to make an RLS error go away.
- Key naming: this codebase uses Supabase's current naming -
  `NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY`, not the legacy `ANON_KEY`. Check which the repo
  uses before adding an env var; mixing the two produces a confusing 401.

## The cookie `setAll` swallow is deliberate

The server factory looks like this, and the empty `catch` is load-bearing:

```ts
import 'server-only';
import { cookies } from 'next/headers';
import { createServerClient } from '@supabase/ssr';

export async function createSupabaseServer() {
  const cookieStore = await cookies();            // await: Next 15+ makes this async
  return createServerClient(url, publishableKey, {
    cookies: {
      getAll: () => cookieStore.getAll(),
      setAll: (toSet) => {
        try {
          for (const { name, value, options } of toSet) cookieStore.set(name, value, options);
        } catch {
          // Server Components cannot set cookies. Middleware refreshes the session instead.
        }
      },
    },
  });
}
```

Do not "fix" that catch by logging an error in it - it fires on every Server Component
render. Do not drop `setAll` entirely either: without it, a refreshed token is never
persisted and the user is silently logged out an hour later.

Because Server Components cannot write cookies, **session refresh must happen in
middleware**. If users are being logged out or `getUser()` returns null intermittently,
check that middleware exists and that its matcher actually covers the failing route before
touching anything else.

## Auth: `getUser`, not `getSession`

In server code always use `supabase.auth.getUser()`. It validates the JWT with Supabase.
`getSession()` reads the cookie without verifying it, so it is spoofable and must not gate
anything that matters. Treat a `getUser()` null as unauthenticated and redirect; do not
fall through to a query and rely on RLS to return nothing.

## RLS is the authorization layer

- Every table is RLS-enabled from the migration that creates it, not later.
- Policies are written per operation (`select`, `insert`, `update`, `delete`). A single
  `for all` policy is almost always wrong, because `insert` needs `with check` and `select`
  needs `using`.
- Multi-tenant tables filter on the tenant, derived from the JWT, not from a client-supplied
  id. Never trust a `tenant_id` that arrived in a request body.
- Also filter in the query. RLS is the backstop, not the business logic - a query that
  returns the right rows only because of RLS is one policy edit away from a data leak.

## Generated types, not casts

`Database` types are generated, never hand-written:

```bash
supabase gen types typescript --project-id <ref> > src/lib/supabase/database.types.ts
```

Pass them in: `createServerClient<Database>(...)`.

When an insert or update errors with a type of `never`, **the generated types are stale or
missing** - that is what `never` means here. Regenerate them. Casting to silence it (`as
never`, `as any`) compiles and then fails at runtime on the first column rename. See
`ts-strict-triage` for the full rule.

## Query shapes worth knowing

- `.select('*, author:profiles(*)')` returns an **object** for a to-one relationship and an
  **array** for a to-many. Getting this wrong is the single most common source of the join
  type errors in this codebase.
- `.single()` throws on zero rows; `.maybeSingle()` returns null. Use `maybeSingle` for
  lookups that may legitimately miss.
- Always destructure and check `error` before using `data`. Supabase does not throw on a
  failed query, so an unchecked call fails as a confusing null downstream rather than at the
  call site.

## Environment variables

Validate at the edge of the process, in one module (`lib/env.ts`), and import from there:

```ts
export const publicEnv = {
  supabaseUrl: required('NEXT_PUBLIC_SUPABASE_URL', process.env.NEXT_PUBLIC_SUPABASE_URL),
  supabasePublishableKey: required('NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY', process.env.NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY),
};
```

`process.env.FOO!` scattered through the app turns a missing variable into a 500 at 3am
instead of a startup error. Keep `.env.example` current in the same commit that adds a
variable - a new variable that only exists in your shell is a broken deploy for everyone
else. See `deploy-triage` for syncing it to the host.
