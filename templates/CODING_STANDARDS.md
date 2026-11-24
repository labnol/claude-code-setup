# Coding standards

`code-review` checks every change against this file. Keep it short. Each rule is a judgement call. If a tool can check a rule, make it a lint rule instead, and delete the rule here. Give each lint rule an error message that tells the agent how to fix the cause, not only what is wrong.

Lint and format rules come from `@labnol/js-config`. The rules marked **(lint)** below are also in `eslint.config.js` as warnings. When the old code has no warnings for a rule, change it to an error there and delete the rule here.

## Folders

- Code that runs in different places lives in different top-level folders: Apps Script code, the React UI and Firebase Functions. Do not import across them. Only constants and helpers in `shared/` cross over. **(lint)**

## React

- No `useEffect` in feature code. Use it only inside hooks in `hooks/` or `shared/`. Feature code calls those hooks. **(lint)**
- No `setTimeout(…, 0)`, `requestAnimationFrame` or `requestIdleCallback` as a fix for a timing problem. Find the cause. Timers that spread make the app lag. **(lint, for `setTimeout(…, 0)` only)**

## Data and APIs

- All network calls go through one API client. No raw `fetch` in components. **(lint)**
- Read URL and search params through one helper. No magic strings.
- Put complex UI state in a reducer with tests, not in many `useState` calls.
- Delete data softly: mark it as archived. Do not hard-delete user data.

## Apps Script

- No calls to `SpreadsheetApp`, `GmailApp`, `DriveApp` or other services inside loops. Read and write in batches. **(lint, for calls on the service name only)**

## Comments

- Write few comments. The code and the test names explain what the code does.
- A comment next to a workaround usually means the design is wrong. Fix the design instead of explaining it.
- Record why a decision was made in an ADR, not in a comment.
- No notes to a future session, such as "TODO for the next agent".
- No new Markdown files unless someone asked for one. Agents use them to justify shortcuts, or to turn a small correction into a rule forever.

## Workarounds

- If the same workaround appears in two unrelated places, stop. Fix the cause in one place.
