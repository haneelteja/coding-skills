---
name: ts-strict-triage
description: Playbook for fixing strict-TypeScript errors that block a production build - Supabase "never" types on insert/update, join results that are arrays vs objects, noUncheckedIndexedAccess, unsupported type comparisons, and when relaxing a tsconfig flag is and is not acceptable. Use when a build fails type-checking, when reaching for "as any"/"as never"/"@ts-expect-error", or when considering loosening tsconfig.
---

# Strict TypeScript build triage

A build that fails type-checking in CI but not locally, or a cast added to get a deploy
out, is the pattern this skill exists to interrupt. The cast ships the bug; the type error
was the only thing that knew about it.

## Order of operations

1. **Reproduce the exact failure locally** before editing anything:
   `npx tsc --noEmit -p <tsconfig>` for the failing workspace, then the real build command.
   A local dev server does not type-check the way `next build` does, which is why these
   only ever appear in CI.
2. **Read the whole error.** TypeScript reports the outermost mismatch first; the real
   cause is usually in the last "Type 'X' is not assignable to type 'Y'" line.
3. **Fix the type at its source** - the generated types, the function signature, the schema.
4. Only if 3 is genuinely impossible, narrow with a *checked* guard.
5. A cast is a last resort, and it gets a comment saying why and what would remove it.

## `never` on a Supabase insert or update

```
Argument of type '{ title: string }' is not assignable to parameter of type 'never'
```

**This is not a TypeScript problem.** `never` is what `supabase-js` resolves the row type
to when it cannot find the table in your `Database` type. Causes, in order of likelihood:

1. `database.types.ts` is stale - the table or column was added by a migration and types
   were never regenerated.
2. The client was created without the generic: `createClient(...)` instead of
   `createClient<Database>(...)`.
3. The table lives in a non-`public` schema and the client was not given `{ db: { schema } }`.

The fix is to regenerate and wire up the types:

```bash
supabase gen types typescript --project-id <ref> > src/lib/supabase/database.types.ts
```

`as never` makes the error disappear and keeps the mismatch. The next column rename then
fails as a silent 400 from PostgREST at runtime, with no compile-time signal anywhere.

## Join results: array or object

```
Property 'name' does not exist on type '{ name: string }[]'
```

A nested select returns an **array** for a to-many relationship and an **object** for a
to-one. Three real causes, each with a different fix:

- The relationship genuinely is to-many: handle the array - `row.contacts[0]?.name` or map.
- It is to-one but Supabase inferred to-many because the FK has no unique constraint: add
  the constraint, regenerate types. This is the correct fix and it also fixes the database.
- You used `.select('contacts(*)')` where `.select('contacts!inner(*)')` or `.single()` was
  meant.

`as unknown as Foo` is the double-cast that defeats TypeScript's own protection against
unrelated-type casts. If you write one, you are asserting a shape no one checked. Prefer a
runtime check at the boundary (Zod, or a hand-written guard) and let the type follow from it.

## `noUncheckedIndexedAccess`

This flag is on in these repos. `arr[0]` is `T | undefined`, and that is correct - the
array may be empty. Handle it:

```ts
const first = rows[0];
if (!first) return null;          // or throw, or default
```

Not `rows[0]!`. The non-null assertion is a claim that the array is never empty, which is
exactly the claim that produces "cannot read property of undefined" in production.

## "This comparison appears to be unintentional"

TypeScript has already narrowed the value to a type that cannot equal the operand - so the
branch is dead code. Delete the branch. Do not widen the type to make the comparison legal
again: that restores the compile error's root cause and keeps the dead branch. If the
branch *should* be reachable, the narrowing upstream is wrong, and that is the bug.

## When relaxing a tsconfig flag is acceptable

Rarely, and never as a step in getting a deploy out. Acceptable:

- `skipLibCheck: true` - standard; third-party `.d.ts` files are not your problem.
- Scoping a flag down to one workspace in a monorepo while the rest stays strict.

Not acceptable:

- Turning off `strict`, `strictNullChecks`, or `noUncheckedIndexedAccess` repo-wide to clear
  a build. That converts every one of these errors into a future runtime failure at once.
- Adding `ignoreBuildErrors: true` to `next.config`, or `continue-on-error` to the
  type-check CI step. The build is then green and meaningless.

If a deploy truly must go out before a correct fix exists, the narrowest possible
`@ts-expect-error` on the single line, with a comment and a tracking note, beats both a
config change and an `as any` - it is scoped, it is greppable, and it fails loudly the day
the underlying type is fixed.

## Before you commit

- `npx tsc --noEmit` clean for every workspace you touched, not just the one that failed.
- Grep your own diff for `as any`, `as never`, `as unknown as`, `!`, `@ts-ignore`. Each one
  needs a reason in the commit message, or it should not be there.
- Prefer `@ts-expect-error` over `@ts-ignore`: it errors once the suppression is unnecessary.
