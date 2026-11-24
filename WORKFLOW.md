# How I work with Claude Code

I do two kinds of work: I change existing codebases, and I build new Google Workspace add-ons. Most add-ons have an Apps Script part, Firebase Functions and a React UI. This file says which skills to use for each task.

## The rule of thumb

- Use the mattpocock skills to plan: what to build, and in which tickets.
- Use pstack to do one task with rigor and to prove that it works.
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
5. `/pstack:architect`: sketch the types and signatures of the core modules before the code. Mistakes here cost the most to fix later.
6. `/implement`: do one ticket at a time. It runs `tdd`, then `code-review`.
7. `pr`: Claude writes the PR description.

## Find and fix bugs

1. `/pstack:poteto-mode`, then describe the bug. It uses its bug-fix playbook: reproduce the bug, find the root cause, fix it, prove the fix. For a small bug, `diagnosing-bugs` does the same loop with less ceremony.
2. If I do not know that part of the code, start with `/pstack:how`. To learn why the code is built the way it is, use `/pstack:why`.
3. If the fix changes `shared/` or code that many parts use, run `/pstack:blast-radius` before I merge.

To find bugs that I do not know about yet, run `/review-issues` on a folder. It writes the findings to `issues.md`. Then fix each finding with step 1.

## Improve the codebase

1. `/improve-codebase-architecture`: it writes an HTML report of the places to improve. I pick one, and it asks me questions about it.
2. `/to-tickets`, then `/implement`: make the change in small steps.
3. `/pstack:correct`: use it when Claude makes the same mistake again and again in a repository. It changes the mistake into a type, a lint rule or a test, so that the mistake cannot happen again.

## Fix bottlenecks

1. `/pstack:poteto-mode`, then say "this is slow", with what is slow and how slow. It uses its performance playbook, which measures before it changes code.
2. `/pstack:benchmark-checklist`: check a speedup number before I trust it.
3. For the React UI, run `react-doctor` and follow `vercel-react-best-practices`.
4. For Apps Script, look first for calls to `SpreadsheetApp`, `GmailApp` and other services inside loops, and for quota limits. Ask Claude to find those calls and batch them.

If the repository has a list of performance findings, such as `PERFORMANCE_REVIEW_FINDINGS.md`, give the findings to step 1 one at a time.

## Before I merge an important change

- `code-review`: it checks the change against the coding standards and against the spec.
- `/pstack:interrogate`: use it for a risky change. Several models try to break the change.

## At the end of a session

- `/handoff`: use it when the work continues in a new session.
- `/pstack:reflect`: use it from time to time, so that the skills learn from what went wrong.

## Quick reference

| I want to | Use |
|---|---|
| Plan a feature or an add-on | `/grill-me`, `/to-spec`, `/to-tickets` |
| Design the core modules | `/pstack:architect` |
| Write the code for tickets | `/implement` |
| Do one task with rigor | `/pstack:poteto-mode` |
| Understand code | `/pstack:how`, `/pstack:why` |
| Fix a bug | `/pstack:poteto-mode` or `diagnosing-bugs` |
| Find unknown bugs | `/review-issues` |
| See what a change can break | `/pstack:blast-radius` |
| Improve the architecture | `/improve-codebase-architecture` |
| Stop a repeated agent mistake | `/pstack:correct` |
| Fix slow code | `/pstack:poteto-mode`, `/pstack:benchmark-checklist`, `react-doctor` |
| Review before a merge | `code-review`, `/pstack:interrogate` |
| Continue in a new session | `/handoff` |
| Plan a very large piece of work | `/wayfinder` |
