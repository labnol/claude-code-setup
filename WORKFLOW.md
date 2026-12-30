# How I work with Claude Code

Find your task below and type the commands in order. Or type `/guide` and what you want to do, in any project. Claude reads this file and tells you the next step.

Before each task:

- Start a fresh session: open a new terminal, or type `/clear`.
- Run `git status`. It must be clean. Work on a new branch.
- Put a `/command` at the **start** of your message. Claude Code ignores it in the middle.

## First time in a repo

Type `/setup-repo` once per repo. Claude shows you a plan. Then it sets up lint and format, tests, `CLAUDE.md`, `CODING_STANDARDS.md` and a verification skill, so that it can open your app and prove that a fix works. Claude can only be as good as the checks it can run.

My lint rules start as warnings. When the old code has no warnings for a rule, change `'warn'` to `'error'` in `eslint.config.js`.

Added or moved a page, or changed how login works? Run `/pstack:maintain-verification-skill`. It may open a PR with fixes.

## Build a feature

Small change in one file? Just ask, then say "ship". Claude checks a small diff itself and runs `code-review` on a larger one. Many unknowns? Type `/wayfinder` first.

Plan in one session. Build in the next one.

1. `/grill-with-docs`: say **why** you want the feature, not only what. Paste the client email or your notes. Claude writes the terms in `GLOSSARY.md` and the decisions in ADRs. You lead. Stop when you notice that you only say "yes".
2. Look or feel unclear? Say "build 3 prototypes behind a switcher, and show me screenshots". Pick one.
3. `/handoff build this feature`, then `/clear`. Claude writes the plan to a file and shows you the path.
4. `/implement` and that path. Claude builds the feature with tests, commits it, runs `code-review` and fixes what it finds.
5. Test it yourself. Ask Claude to fix what is wrong. Were the fixes large? Type `/code-review main` again.
6. Say "ship". Claude opens a PR, waits for the checks and merges it. If the code changed after the last review, it reviews the branch first.
7. Did you start with `claude -w`? Type `/done`. Claude checks that everything is merged, deletes the worktree and its branches, and closes the session.

For a new add-on, start from my [Apps Script starter template](https://github.com/labnol/apps-script-starter).

## Build a big feature

Use a spec and tickets when the work takes several days, or when many agents should build parts of it at once.

1. Do steps 1 and 2 of [Build a feature](#build-a-feature).
2. `/to-spec`: Claude writes the spec. Check the list of modules it will change. Ask "why this design and not another?".
3. `/to-tickets`: Claude splits the spec into small tickets. The first ticket must go through every layer and show something you can see. Reject "build the database first".
4. `/clear`, then `/implement` and the first ticket. Check it well. Every other ticket builds on it.
5. `/clear`, then `/implement-spec` and the spec. Claude builds the other tickets at once and runs `code-review`. It takes about an hour.
6. Test it yourself. Write each problem down as an issue.
7. Review it: see [Review a big change](#review-a-big-change). Then close the spec. An old spec misleads the next session.

## Fix a bug

1. Paste the bug report. Say "restate in plain English what you think the problem is".
2. Claude reproduces the bug, fixes it and adds a test.
3. Say "show me proof: a screenshot or the output". Passing tests are not proof.
4. Did the fix touch shared code? `/pstack:blast-radius` shows what else could break.
5. Say "ship". Claude reviews the fix, opens a PR, waits for the checks and merges it.

## Make slow code fast

1. Say what is slow and how slow. Ask Claude to **measure first**: a performance trace in Chrome for a page, `node --cpu-prof` for Node code, `react-doctor` for React.
2. `/pstack:benchmark-checklist`: it checks that the measurement is sound.
3. Claude fixes the slowest part.
4. `/pstack:benchmark-checklist` again: it checks that the speedup is real.

Apps Script: ask Claude to find calls to Google services inside loops, and batch them.

## Clean up messy code

1. `/improve-codebase-architecture`: Claude shows a report. Pick one item.
2. `/to-tickets`, then `/implement`: change it in small steps.
3. `/pstack:blast-radius` before you merge.

- Don't understand some code? `/pstack:how`.
- Before you remove a workaround or code that looks odd: `/pstack:why`.
- A React component has too many props? Say "use composition patterns".
- Too many comments? `/pstack:no-comments`.

## Find hidden bugs

Type `/review-issues` and a folder. Claude lists the problems in `issues.md`. Fix them one at a time with [Fix a bug](#fix-a-bug).

Changed `firestore.rules` or `storage.rules`? Say "audit the Firebase rules".

## Review a big change

You don't need to read every line. `code-review` already checked the code against `CODING_STANDARDS.md`.

1. Read the **one-way doors**: changes that are hard to undo, such as `firestore.rules`, Apps Script scopes or data migrations.
2. Check `package.json`. Ask why for each new package.
3. Read the test assertions, not the pass count. Delete a test that mocks the code it should test.
4. Skim the rest. Look at the proof first: screenshots and videos.
5. Merge.

After a big feature, or a session with many mistakes, type `/retro`. Claude turns your PR comments and the session logs into lint rules, tests and lines in `CODING_STANDARDS.md`.

## Claude is stuck

- Hard problem, or code you didn't write? Type `/effort high`.
- Same fix failed three times? Press `Esc`, type `/clear`, and describe the problem again with what you learned.
- Still stuck? Ask another developer to look at it with you.

## What happens on its own

- After each edit, Claude formats the file.
- Before Claude says "done", the files it changed must pass lint and tests. Run `npm install` in the repo first, or nothing gets checked.
- Claude can't read `.env` files.
- Claude must ask before it edits lint, test or type config, `firestore.rules`, `storage.rules`, `appsscript.json` or a GitHub workflow.
- Claude must ask before it deploys, publishes, force-pushes or throws away changes.

## Rules of thumb

- Measure or reproduce first. Fix second. Prove it third.
- One task per session. Claude gets worse after about 100K tokens. When the plan is done, or when the `ctx` bar turns amber, type `/handoff`, then `/clear`, and paste the path of the notes.
- Review each branch before you merge it. Skip the review for a typo, a dependency bump, a small config edit or an image swap.
- "ship" runs the review for you. A diff under about 50 changed lines in one package, with no new files, gets a quick check in place of the full `code-review`. The rules are in `settings/CLAUDE.md`.
- Did Claude make the same mistake twice? Fix it as high in this list as you can: change the code so the mistake can't be written, add a lint rule or a test, add a line to `CODING_STANDARDS.md`. Review by hand costs the most.
- Keep `CLAUDE.md` short. It costs tokens in every session.
- Delete Markdown files that you didn't ask for.
- A timer as a quick fix, or a comment that explains a workaround, is a warning sign. Ask for the real fix.

## pstack

pstack has about 60 skills. Use only the ones that this page names. Use `/writing-voice` for product docs and blog posts. It picks the style based on where the article will appear. When editing a guide, compare each section with the original and keep useful explanations. Use `/pr` for PR descriptions. Leave `/pstack:poteto-mode` alone because the skills above do the same jobs.
