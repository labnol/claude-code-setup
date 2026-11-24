# How I work with Claude Code

Find what you want to do. Type the commands in order. That's it.

| I want to | Go to |
|---|---|
| Start working in a repo for the first time | [1. First time in a repo](#1-first-time-in-a-repo) |
| Build something new | [2. Build something new](#2-build-something-new) |
| Fix a bug | [3. Fix a bug](#3-fix-a-bug) |
| Make slow code fast | [4. Make slow code fast](#4-make-slow-code-fast) |
| Clean up messy code | [5. Clean up messy code](#5-clean-up-messy-code) |
| Find bugs I don't know about | [6. Find hidden bugs](#6-find-hidden-bugs) |
| Stop for the day | [7. Stop for the day](#7-stop-for-the-day) |
| Learn from a big piece of work | [8. Look back with retro](#8-look-back-with-retro) |

## Start each session

Type `/i-have-adhd`. Claude then answers with the next action first, in numbered steps, and tells you which step you are on. Say "stop adhd mode" to turn it off.

## What happens on its own

You don't type anything for these. `setup.sh` turned them on.

- **After each edit**, Claude formats the file with the project's Prettier or Biome.
- **Before Claude says "done"**, it must pass the project's type check, lint and tests for the files it changed. If a check fails, Claude keeps fixing.
- **Claude can't read or edit `.env` files.** It must ask you before it edits `tsconfig`, ESLint, Prettier, Biome or Vitest config.
- **Type errors show up after each edit**, so Claude sees them at once.
- **Security problems get flagged** while Claude writes code.

Checks run only when the project has the tool installed. Run `npm install` in a repo first, or nothing gets checked.

## 1. First time in a repo

Do this once per repo.

1. `npm install` in each folder that has a `package.json`.
2. `/init`: Claude writes `CLAUDE.md`, its notes about the repo.
3. `/setup-matt-pocock-skills`: pick "local markdown" if the repo has `issues.md`.
4. `/pstack:create-verification-skill`: Claude learns to open and click through your app, so it can prove a fix works.
5. `/insecure-defaults:audit`: Claude looks for hardcoded secrets, default passwords and unsafe settings. It takes a while.
6. Write `CODING_STANDARDS.md`: a short list of rules you care about, for example "no `as` casts" or "use the shared `fetchJson` helper". `code-review` checks every change against it. Start with 5 rules and add more after each review.

## 2. Build something new

First, pick by size:

| Size | Do this |
|---|---|
| Small: one file, clear change | Just ask. No skills needed. |
| Feature: a few days of work | The steps below. |
| Huge: many unknowns | `/wayfinder` first. |

1. `/grill-with-docs`: tell Claude **why** you want the feature, not only what. Add "ask me one question at a time". Claude writes down the terms in `GLOSSARY.md` and the decisions in ADRs, so later sessions don't undo them.
2. Look or feel unclear? Say "build 3 prototypes". Pick one. A bad one teaches you a lot too.
3. `/to-spec`: Claude writes the spec.
4. `/compact`: the talk is now in the spec, so this is safe.
5. `/to-tickets`: Claude splits the spec into small tickets.
6. `/implement-spec`: Claude builds all tickets, many at once, each in its own worktree. Go do something else.
7. Claude runs `code-review` at the end. It checks `CODING_STANDARDS.md` and looks for work the spec didn't ask for.
8. You review only the **one-way doors**: changes that are hard to undo. For example `firestore.rules`, Apps Script scopes, data migrations. Skim the rest.
9. Test it yourself. Then `/retro`: see [8. Look back with retro](#8-look-back-with-retro).
10. Say "write the PR".

For a new add-on, start in a copy of `~/code/apps-script-starter`. For one small ticket, use `/implement` instead of `/implement-spec`.

## 3. Fix a bug

1. Describe the bug: what you did, what happened, what should happen.
2. `diagnosing-bugs` starts on its own. It reproduces the bug, fixes it and adds a test.
3. If the fix touched shared code: `/pstack:blast-radius`: what else could break.

Stuck, or code you didn't write? Type `/effort high` first.

## 4. Make slow code fast

1. Say what is slow and how slow. Ask Claude to **measure first**.
   - Web page or UI: "record a performance trace in Chrome".
   - Node code: "profile it with `node --cpu-prof`".
   - React: `react-doctor`.
2. Claude fixes the slowest part.
3. `/pstack:benchmark-checklist`: check that the speedup is real.

Apps Script: ask Claude to find `SpreadsheetApp`, `GmailApp` and other service calls inside loops, and batch them.

## 5. Clean up messy code

1. `/improve-codebase-architecture`: Claude shows a report of what to improve. Pick one.
2. `/to-tickets`, then `/implement`: change it in small steps.
3. `/pstack:blast-radius`: before you merge.

Don't understand a part of the code? `/pstack:how`.

A React component has too many props? Say "use composition patterns".

## 6. Find hidden bugs

1. `/review-issues` on a folder: Claude lists problems in `issues.md`.
2. Fix them one at a time with [3. Fix a bug](#3-fix-a-bug).

Before you merge something important: "run code-review".

Changed `firestore.rules` or `storage.rules`? Say "audit the Firebase rules".

## 7. Stop for the day

- Work not finished? `/handoff`: Claude writes notes, so the next session can continue.

## 8. Look back with retro

Do this after a big feature, or after a session where Claude made many mistakes.

1. `/retro`: Claude reads the session logs and finds why things went wrong.
2. It suggests fixes for next time. Accept the ones you like:
   - A mistake that a tool can catch becomes a lint rule, a type or a test.
   - A judgement call becomes a line in `CODING_STANDARDS.md`.
   - Missing knowledge becomes a doc that `CLAUDE.md` points to.

Your review comments are the best input. Write them on the PR first, then run `/retro`.

## Rules of thumb

- Measure or reproduce first. Fix second. Prove it third.
- One task per session. Start a new session for a new task.
- If Claude makes the same mistake twice, run `/retro`. Prefer a lint rule over a line of text. Start a new lint rule as a warning, and make it an error once the old code is fixed.
- Keep `CLAUDE.md` short. Rules for reviews go in `CODING_STANDARDS.md`.
- Start a fresh session after a big step. Claude gets worse and costs more in a very long session.
- Too many code comments? A comment next to a workaround often hides a bad fix. Ask Claude to fix the code instead.
- Don't use `/pstack:poteto-mode`. Matt Pocock's skills do the same jobs.

## pstack: only these four

| Command | When |
|---|---|
| `/pstack:how` | You don't understand some code. |
| `/pstack:blast-radius` | You changed shared code. |
| `/pstack:benchmark-checklist` | You measured a speedup. |
| `/pstack:create-verification-skill` | Once per repo. |

If you haven't used any of these for a month, uninstall pstack: remove its line from `settings/plugins.txt` and run `claude plugin uninstall pstack@cursor-plugins`.
