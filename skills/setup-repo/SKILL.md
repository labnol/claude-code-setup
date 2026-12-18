---
name: setup-repo
description: Prepare a JavaScript repository for work with Claude Code - lint, format, tests, CLAUDE.md, coding standards, verification skill. Run once per repository.
disable-model-invocation: true
---

Prepare this repository so that every later session has checks it can run and rules it can read. The stop hook runs ESLint and the related tests on each file Claude edits, so a repository without them has no gate.

The projects are JavaScript. Leave TypeScript and type checks alone unless the repository already has them.

Do the steps in order. Each step is **idempotent**: first look at what exists, and skip the step when its end state is already true. Ask the user before you replace a file that exists. Do the steps yourself: the user answers questions, not chores.

## 1. Survey

List each folder that has a `package.json` (skip `node_modules`). For each one, record:

- its **kind**: `appsscript` if it has `appsscript.json` or `.clasp.json`. `react` if `react` is a dependency. Otherwise `node`.
- what it has now: `node_modules`, an ESLint config, a Prettier config, a test runner, `lint` and `test` scripts.

Show the user the table and the steps you will do. Done when the user agrees to the plan.

## 2. Install

Run `npm install` in each folder that has no `node_modules`. Done when each folder has `node_modules`.

## 3. Lint and format with `@labnol/js-config`

For each folder:

1. Install `@labnol/js-config`. Then read `node_modules/@labnol/js-config/README.md` and follow it for this kind: the extra React packages, the `.npmrc` line, the Prettier line in `package.json`, and the packages to remove from `devDependencies`.
2. Run `cp "${CLAUDE_SKILL_DIR}/../../templates/eslint/<kind>.js" eslint.config.js`. Copy with `cp`: the `..` in this path works only in the shell, because the skill folder is a link. In the `except` list, change the folder name to the name of this folder. Match the `files` and `ignores` globs to the real layout: where the feature code, the hooks and the API client live.
3. If the folder had its own ESLint or Prettier config, show the user the rules that the old config had and the new one lacks. Keep the ones they want as overrides after the preset. Then delete the old config.
4. Add the scripts `"lint": "eslint ."` and `"format": "prettier --write ."` if they are missing.
5. Run `npx eslint .` and report the count of errors and warnings for each rule.

Claude Code asks the user to approve each edit to a lint or format config. That is expected.

Leave the old code as it is. A fix of every old finding is a separate task: offer `npx eslint . --fix` as its own commit, and tell the user to make an issue for the rest. The workflow rules in the template are warnings, so old code does not block work.

Done when `npx eslint .` runs without a config error in each folder.

## 4. Tests

For each folder with no test runner, add Vitest and the script `"test": "vitest run"`. Apps Script code has no local runtime: test the pure functions, and leave the calls to Google services untested. Write one real test for an existing pure function, so the runner has something to run.

Done when `npm test` passes in each folder.

## 5. Project docs

1. `CLAUDE.md`: if there is none, run the `init` skill. Keep it short: how to run, test and deploy, and what a new session cannot find by looking.
2. `CODING_STANDARDS.md`: if there is none, run `cp "${CLAUDE_SKILL_DIR}/../../templates/CODING_STANDARDS.md" .` in the repository root. Delete the sections that do not fit this repository.
3. Run the `setup-matt-pocock-skills` skill. Recommend "local markdown" when the repository has an `issues.md`.

Done when the three exist and `CLAUDE.md` names `CODING_STANDARDS.md`.

## 6. Verification skill

Run `pstack:create-verification-skill`. Ask it for a small CLI to control the app (`doctor`, `snapshot`, `screenshot`, `console`, `trace`) and a feature map: each feature and how to reach it.

Done when Claude can open the app and show a screenshot of one feature.

## 7. Security audit

`insecure-defaults:audit` runs many agents and uses a lot of tokens. Ask the user if they want it now. If not, tell them to run `/insecure-defaults:audit` before the next release.

## 8. Report

Commit the setup in small commits: lint and format, tests, docs. Then tell the user:

- what each folder has now;
- the ESLint counts from step 3;
- each step that you skipped, and why;
- what they must do next, for example the `--fix` commit or the audit.
