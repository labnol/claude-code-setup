---
paths:
  - "**/*.{js,jsx,mjs,cjs,ts,tsx}"
---

# JavaScript

- ES modules, `export const fn = () => {}`, named exports only (no `export default`), `.js` extensions in imports.
- Short functions with early returns; one-line short guards (`if (!sheet) return null;`).
- Plain objects with methods for stateful singletons (`export const Process = { ... }`), cached lazily via module `let` or `this.value`.
- Simple destructuring defaults (`({ items = [] } = {})`) and `?.`; build URLs, queries, and multi-line strings with arrays + `.join()`.
- Keep constants in UPPER_SNAKE objects in `constants/` (with trailing comments when non-obvious) and use them as computed keys (`{ [JOB.STATUS]: 'queued' }`).
- Keep inputs immutable (`toSorted()`, `toReversed()`, spread, `map`).
- Read identity and plan fields (`userId`, `email`, `edition`, quota) on the server from the auth token, never from the client payload.

## Errors & comments

- Catch errors once at the entry point (UI/trigger/HTTP handler) and return `{ error: message }` across the UI boundary. Only non-critical calls (toasts, flushes, logging) may swallow errors, with a comment explaining why.
- Inline comments (1–2 lines) only for non-obvious _why_ (API quirk, workaround, limit). Compact JSDoc (`/** @param ... @returns ... */`) only on exported or shared helpers where types aren't obvious.

## Stack-specific

- **Node backend:** inline parameterized SQL with `?` placeholders (no ORM/query builder); wrap shared resources in a helper like `withDbConnection(cb)`.
- **Google Apps Script** (projects with `appsscript.json`): batch `getValues`/`setValues`, keep `SpreadsheetApp`/`DriveApp` calls out of loops, and stop long jobs cleanly before the 6-minute limit so the next run resumes.
