# How I work with Claude Code

I do two kinds of work: I change existing codebases, and I build new add-ons. Most of my code is JavaScript, TypeScript and React. This file says which skills to use for each task.

## The rule of thumb

- The mattpocock skills are my only workflow. I use them to plan, build, debug and review.
- pstack is a toolbox. I use four of its tools when a task needs them, and I do not use `poteto-mode`. See "The pstack toolbox" below.
- For bugs and slow code, first reproduce or measure. Then change the code. Then show that the change worked.

## Once per repository

Do these steps before the first real task in a repository.

| Step | Why |
|---|---|
| `/init` | It writes a `CLAUDE.md` with the build, deploy and test commands. Each new session then starts with this knowledge. Tell it to read `DEVELOPER_GUIDE.md` if the repository has one. |
| `/setup-matt-pocock-skills` | It tells the planning skills where tickets go. If the repository keeps `issues.md`, choose the local Markdown tracker. |
| `/pstack:create-verification-skill` | This step is the most important. It makes a skill that drives the app the way a user does. Claude can then show that a fix works, not only say so. For an add-on, start with the React UI on the Vite dev server. |
| `/grill-with-docs` on the domain | It starts a `GLOSSARY.md` with the terms of the project, for example merge, campaign, pixel and quota. Claude then uses the same words that I use. |

Also delete old tool folders that I no longer use, for example `.planning/` from the GSD workflow.

## Build a new add-on

1. Start from `~/code/apps-script-starter`.
2. `/grill-me`: decide the scopes, quotas, triggers and UI before any code.
3. `/to-spec`: write the spec.
4. `/to-tickets`: break the spec into tickets.
5. `/implement`: do one ticket at a time. It runs `tdd`, then `code-review`.
6. `pr`: Claude writes the PR description.

For the core modules, tell `/implement` to sketch the types and function signatures first and to wait for my review before it writes the code. Mistakes there cost the most to fix later.

## Find and fix bugs

1. If I do not know that part of the code, start with `/pstack:how`.
2. `diagnosing-bugs`: describe the bug. It reproduces the bug, finds the root cause, fixes it and adds a regression test.
3. If the fix changes `shared/` or code that many parts use, run `/pstack:blast-radius` before I merge.

For a bug in code that I did not write, or for a flaky test, raise the effort first: `/effort high`.

To find bugs that I do not know about yet, run `/review-issues` on a folder. It writes the findings to `issues.md`. Then fix each finding with step 2.

## Improve the codebase

1. `/improve-codebase-architecture`: it writes an HTML report of the places to improve. I pick one, and it asks me questions about it.
2. `/to-tickets`, then `/implement`: make the change in small steps.
3. Before I merge a change to shared code, run `/pstack:blast-radius`.

When Claude makes the same mistake again and again in a repository, add a permanent fix: a lint rule, a type, a test or a line in `CLAUDE.md`.

## Fix bottlenecks

1. Measure first. Tell Claude what is slow and how slow. Then ask it to measure before it changes code. For the UI, use a browser performance trace. For Node code, use `node --cpu-prof`.
2. `diagnosing-bugs`: treat the slow path like a bug. Find the cause, fix it, then measure again.
3. `/pstack:benchmark-checklist`: check the before and after numbers before I trust a speedup.
4. For the React UI, run `react-doctor` and follow `vercel-react-best-practices`.
5. For Apps Script, look first for calls to `SpreadsheetApp`, `GmailApp` and other services inside loops, and for quota limits. Ask Claude to find those calls and batch them.

If the repository has a list of performance findings, such as `PERFORMANCE_REVIEW_FINDINGS.md`, fix the findings one at a time.

## Before I merge an important change

- `code-review`: it checks the change against the coding standards and against the spec.
- `/pstack:blast-radius`: use it when the change touches code that other parts depend on.

## At the end of a session

- `/handoff`: use it when the work continues in a new session.

## The pstack toolbox

I keep pstack installed for these four tools only. They do things that the mattpocock skills do not do.

| Tool | Use it when |
|---|---|
| `/pstack:how` | I must understand unfamiliar code before I change it. |
| `/pstack:blast-radius` | A change touches shared code, and I must know what else it can break. |
| `/pstack:benchmark-checklist` | I measured a speedup or a slowdown, and I must know if the number is real. |
| `/pstack:create-verification-skill` | A repository has no way for Claude to drive the app and prove that a change works. |

I do not use `/pstack:poteto-mode`. Lauren Tan made it for Cursor, and its multi-model steps use only one model in Claude Code. It also competes with `/implement` and `diagnosing-bugs` for the same jobs.

If I do not use a pstack tool for a month, I uninstall pstack: I remove its line from `settings/plugins.txt` and run `claude plugin uninstall pstack@cursor-plugins`.

## Quick reference

| I want to | Use |
|---|---|
| Plan a feature or an add-on | `/grill-me`, `/to-spec`, `/to-tickets` |
| Write the code for tickets | `/implement` |
| Understand code | `/pstack:how` |
| Fix a bug | `diagnosing-bugs` |
| Find unknown bugs | `/review-issues` |
| See what a change can break | `/pstack:blast-radius` |
| Improve the architecture | `/improve-codebase-architecture` |
| Fix slow code | Measure, `diagnosing-bugs`, `/pstack:benchmark-checklist`, `react-doctor` |
| Let Claude prove that a change works | `/pstack:create-verification-skill` |
| Review before a merge | `code-review` |
| Continue in a new session | `/handoff` |
| Plan a very large piece of work | `/wayfinder` |
