# How we work with Claude Code

Find what you want to do. Type the commands in order. That's it.

**New here?** Do the setup in [START-HERE.md](START-HERE.md) first. If a word below is new to you, look it up in its [glossary](START-HERE.md#words-you-will-see).

| I want to | Go to |
|---|---|
| Start working in a repo for the first time | [1. First time in a repo](#1-first-time-in-a-repo) |
| Build something new | [2. Build something new](#2-build-something-new) |
| Fix a bug | [3. Fix a bug](#3-fix-a-bug) |
| Make slow code fast | [4. Make slow code fast](#4-make-slow-code-fast) |
| Clean up messy code | [5. Clean up messy code](#5-clean-up-messy-code) |
| Find bugs nobody knows about yet | [6. Find hidden bugs](#6-find-hidden-bugs) |
| Review a big change | [7. Review a big change](#7-review-a-big-change) |
| Learn from a big piece of work | [8. Look back with retro](#8-look-back-with-retro) |
| Stop for the day | [9. Stop for the day](#9-stop-for-the-day) |
| Get Claude unstuck | [10. Claude is stuck](#10-claude-is-stuck) |

## Start each session

Start each task in a fresh session: open a new terminal, or type `/clear`.

Run `git status` first. It must be clean. Start each feature or fix on a new branch, so you can throw the work away if it goes wrong.

Continuing yesterday's work? `/handoff` showed you the path of its notes file. Paste that path in your first message.

Optional: type `/i-have-adhd` if you like short, step-by-step answers. Claude then answers with the next action first, in numbered steps, and tells you which step you are on. Say "stop adhd mode" to turn it off.

A command like `/to-spec` must be at the **start** of your message. Claude Code ignores it in the middle.

## What happens on its own

You don't type anything for these. `setup.sh` turned them on.

- **After each edit**, Claude formats the file with the project's Prettier or Biome. An edit with a shell command counts too.
- **Before Claude says "done"**, it must pass the project's lint and tests for the files it edited. If a check fails, Claude keeps fixing. Subagents get the same check, so `/implement-spec` is covered.
- **Claude can't read or edit `.env` files.** It can read `.env.example`. It must ask you before it edits `tsconfig`, ESLint, Prettier, Biome, Vitest, Jest or Playwright config.
- **Claude must ask before it edits a one-way door:** `firestore.rules`, `storage.rules`, `appsscript.json` or a GitHub workflow.
- **Claude must ask before it runs** `git push --force`, `git reset --hard`, `git clean`, `firebase deploy`, `clasp push`, `clasp deploy`, `npm run deploy` or `npm publish`. The `npx` forms count too.
- **Security problems get flagged** while Claude writes code.

Checks run only when the project has the tool installed. Run `npm install` in a repo first, or nothing gets checked. A project with a `typecheck` script gets a type check too.

## 1. First time in a repo

Do this once per repo. Type `/setup-repo`. Claude looks at the repo, shows you a plan, then does the work. Answer its questions.

What it sets up:

- **Lint and format:** `@labnol/js-config`, plus our workflow rules as warnings in each `eslint.config.js`.
- **Tests:** Vitest, where a folder has no test runner.
- **Docs:** `CLAUDE.md`, `CODING_STANDARDS.md` and the settings for the mattpocock skills.
- **Verification skill:** Claude can then open and click through your app, so it can prove a fix works.
- **Security audit:** optional, because it takes a while. You can run `/insecure-defaults:audit` later.

Claude can only be as good as the checks it can run. Don't skip lint and tests.

The workflow rules start as warnings, so old code doesn't block you. When the old code has no warnings for a rule, change `'warn'` to `'error'` in `eslint.config.js`.

Added or moved a page, or changed how login works? Run `/pstack:maintain-verification-skill`, so the skill stays in step with the app. It clicks through every feature, so it takes a while. If it finds problems, it opens one pull request with the fixes. Review it like any other PR.

## 2. Build something new

First, pick by size:

| Size | Do this |
|---|---|
| Small: one file, clear change | Just ask. Type `/code-review main` before you merge. |
| Feature: up to a day or two | [A feature](#a-feature). This is the normal way to work. |
| Big feature: several days, or many parts | [A big feature](#a-big-feature). |
| Huge: many unknowns | `/wayfinder` first. |

### A feature

Plan in one session. Build in the next one.

1. `/grill-with-docs`: tell Claude **why** you want the feature, not only what. Paste the client email or meeting notes if you have them. Claude writes the terms in `GLOSSARY.md` and the decisions in ADRs, so later sessions don't undo them. While grilling:
   - **You** lead. Stop when you notice you just say "yes" to everything.
   - Stuck on one hard question? Say "ask me one question at a time until I say otherwise". Say "widen out" when it's settled.
   - Not sure about a name? Say "scenario test these names". Claude tries each name in sample sentences.
   - You decide when an ADR gets written. Say no if Claude writes one without asking.
2. Look or feel unclear? Say "build 3 prototypes behind a switcher, and show me screenshots". Pick one, then improve only that one.
3. `/handoff build this feature`, then `/clear`. Claude writes the plan to a file and shows you the path. Do this even when the `ctx` bar is still green: the build then starts with a clean session.
4. `/implement` and the path of that file. Claude builds the feature with tests, commits it, then runs `code-review` and fixes what it finds.
5. Test it yourself. Ask Claude to fix what is wrong. Did the fixes change a lot? Type `/code-review main` again.
6. Ship it: say "open a PR, wait for the checks, then merge". Does the change touch a one-way door, such as `firestore.rules`? Read [7. Review a big change](#7-review-a-big-change) before you merge.

### A big feature

Use a spec and tickets only when the work takes several days, or when you want many agents to build parts of it at once.

1. Do steps 1 and 2 of [A feature](#a-feature).
2. `/to-spec`: Claude writes the spec. Don't polish it. Check two things:
   - the list of modules it will change. You design each module's interface. Claude fills in the inside.
   - ask "why this design and not another? What are the tradeoffs?"
3. `/compact`: the talk is now in the spec, so this is safe.
4. `/to-tickets`: Claude splits the spec into small tickets. Check that the first ticket goes through every layer and shows something you can see, for example "award points and show them on the dashboard". Reject "build the database first".
5. `/clear`, then `/implement` and the number or path of the first ticket. Check it before you go on. Every other ticket builds on it, so a mistake here repeats in all of them.
6. `/clear`, then `/implement-spec` and the number or path of the spec: Claude builds the other tickets, many at once. It takes about an hour. Go do something else.
7. Claude runs `code-review` at the end. It checks `CODING_STANDARDS.md` and looks for work the spec didn't ask for.
8. Test it yourself. Write each problem down as an issue. Small issues: just ask Claude to fix them, no grilling.
9. Review it: see [7. Review a big change](#7-review-a-big-change). It ends with merge and `/retro`.
10. Close or delete the spec when the work is done. An old spec misleads the next session.

Only one ticket? Skip step 6.

For a new add-on, start from the team's starter template, `apps-script-starter`. Ask a teammate where it is.

## 3. Fix a bug

1. Paste the bug report. Say "restate in plain English what you think the problem is". Correct Claude if it got it wrong.
2. `diagnosing-bugs` starts on its own. It reproduces the bug, fixes it and adds a test.
3. Say "show me proof: a screenshot or the output". Passing tests alone are not proof.
4. If the fix touched shared code: `/pstack:blast-radius` shows what else could break.
5. Type `/code-review main` before you merge.

Stuck? See [10. Claude is stuck](#10-claude-is-stuck).

## 4. Make slow code fast

1. Say what is slow and how slow. Ask Claude to **measure first**.
   - Web page or UI: "record a performance trace in Chrome".
   - Node code: "profile it with `node --cpu-prof`".
   - React: `react-doctor`.
2. `/pstack:benchmark-checklist`: check that the first measurement is sound. A bad baseline sends the fix the wrong way.
3. Claude fixes the slowest part.
4. `/pstack:benchmark-checklist` again: check that the speedup is real.

Apps Script: ask Claude to find `SpreadsheetApp`, `GmailApp` and other service calls inside loops, and batch them.

## 5. Clean up messy code

1. `/improve-codebase-architecture`: Claude shows a report of what to improve. Pick one.
2. `/to-tickets`, then `/implement`: change it in small steps.
3. `/pstack:blast-radius`: before you merge.

Don't understand a part of the code? `/pstack:how`. Before you remove a workaround or code that looks odd, ask `/pstack:why`. It finds the reason in the commits and decisions.

A React component has too many props? Say "use composition patterns".

Many small files that all call each other? Ask for a **deep module**: one small interface with the logic inside it. Then test the module from the outside.

Signs that the design is wrong: a lint rule turned off with a comment, or the same workaround in two places. Fix the design, not each spot.

Too many comments? `/pstack:no-comments`: it finds comments that can go or that hide a workaround, and fixes the ones you accept.

## 6. Find hidden bugs

1. `/review-issues` on a folder: Claude lists problems in `issues.md`.
2. Fix them one at a time with [3. Fix a bug](#3-fix-a-bug).

Changed `firestore.rules` or `storage.rules`? Say "audit the Firebase rules".

## 7. Review a big change

You don't need to read every line. Automated review already checked the code against `CODING_STANDARDS.md`.

1. Say "split this into stacked PRs: two-way doors first, the one-way door last". Optional: "put it behind a feature flag".
2. Read the **one-way doors** carefully: changes that are hard to undo, such as `firestore.rules`, Apps Script scopes or data migrations.
3. Check `package.json`. Claude sometimes adds a package to solve a 10-line problem. Ask why for each new package.
4. Read the test assertions, not only the pass count. Delete a test that mocks the code it should test, or that checks how the code works instead of what it does.
5. Skim the rest. Look at the proof first: screenshots and videos. Now and then, say "walk me through this code". Code you keep is what the next agent copies.
6. When you see a pattern you don't like, write a PR comment like "find a lint rule we can ratchet for this".
7. Merge. Then run [8. Look back with retro](#8-look-back-with-retro). It turns your comments into fixes.

## 8. Look back with retro

Do this after a big feature, or after a session where Claude made many mistakes.

1. Write your review comments on the PR first. They are retro's best input.
2. `/retro`: Claude reads the session logs and your comments, and finds why things went wrong.
3. Accept the fixes you like:
   - A mistake that a tool can catch becomes a lint rule or a test.
   - A judgement call becomes a line in `CODING_STANDARDS.md`.
   - Missing knowledge becomes a doc that `CLAUDE.md` points to.
4. Say "make each fix an issue". Small issues: just ask Claude to fix them.

## 9. Stop for the day

Work not finished? Type `/handoff`. Claude writes notes and shows you the path of the file. Tomorrow, paste that path in your first message.

## 10. Claude is stuck

- Hard problem, or code you didn't write? Type `/effort high`.
- Same fix failed three times? Press `Esc`, type `/clear`, and describe the problem again with what you learned.
- Still stuck? Ask a teammate.

## When you correct Claude

Fix it as high in this list as you can. Higher is cheaper and more reliable:

1. **Code:** change the API or the folder layout, so the mistake can't be written. Example: allow `useEffect` only inside a few hooks.
2. **Checks:** a lint rule or a test. Give the lint rule an error message that says how to fix the cause.
3. **Verification:** Claude runs the app and proves it works.
4. **Words:** a line in `CODING_STANDARDS.md` or `CLAUDE.md`.
5. **You:** reviewing by hand. This is the most expensive.

Order for a bad pattern: first a lint rule, so no new copies appear. Then clean up the old copies, because Claude copies what it sees in the repo.

## Rules of thumb

- Measure or reproduce first. Fix second. Prove it third.
- Tests passing is not proof. Ask for a screenshot or the output.
- Review each branch before you merge it: type `/code-review main`. Skip it when `/implement` or `/implement-spec` already ran it on the latest code, or when the change is minor, such as a typo, a dependency bump or a small config edit.
- One task per session. For a new problem, start a fresh session or a fresh subagent. Claude gets worse and costs more after about 100K tokens. Watch the `ctx` bar in the status line.
- Stop at two moments: when the plan is done, and when the `ctx` bar turns amber. Type `/handoff`, then `/clear`, and paste the path of the notes in your first message.
- Prefer `/clear` to `/compact`. Compact only right after the talk became a document, such as a spec.
- Plan with prototypes, not long documents. Don't ask Claude to attack an abstract plan: it invents risks that will never happen.
- If Claude makes the same mistake twice, run `/retro`. Prefer a lint rule over a line of text. Start a new lint rule as a warning, and make it an error once the old code is fixed.
- Keep `CLAUDE.md` short. Everything in it costs tokens in every session. Rules for reviews go in `CODING_STANDARDS.md`: the reviewer reads them, the builder doesn't need them.
- Don't let Claude write Markdown files you didn't ask for. Delete them in review.
- A quick fix with a timer or a comment that explains a workaround is a warning sign. Ask for the real fix.

## pstack: only these eight

pstack has about 60 skills. Use only the eight below. Don't use `/pstack:poteto-mode`: Matt Pocock's skills do the same jobs.

| Command | When |
|---|---|
| `/pstack:how` | You don't understand some code. |
| `/pstack:why` | You want to know why code is the way it is, before you change it. |
| `/pstack:blast-radius` | You changed shared code. |
| `/pstack:benchmark-checklist` | You measured something: the first measurement and the speedup. |
| `/pstack:create-verification-skill` | Once per repo. `/setup-repo` runs it. |
| `/pstack:maintain-verification-skill` | You added or moved a page, or changed login. It may open a PR. |
| `/pstack:no-comments` | A folder has too many comments. |
| `/pstack:technical-writing` | You write or review docs, a README or a PR description. |

To see how often you use them, run:

```sh
grep -rho --include='*.jsonl' '<command-name>/pstack:[a-z-]*' ~/.claude/projects | sort | uniq -c
```

Claude Code deletes old session logs after about 30 days, so this shows the last month. If the team hasn't used any of these for a month, uninstall pstack: remove its line from `settings/plugins.txt` and run `claude plugin uninstall pstack@cursor-plugins`.
