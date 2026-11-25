---
name: open-pr
description: Branch, commit, run checks, push, open a PR and merge it for the current uncommitted work.
argument-hint: "What the change is, or a branch name"
disable-model-invocation: true
allowed-tools: Bash(git status:*), Bash(git diff:*), Bash(git log:*), Bash(git branch:*), Bash(git switch:*), Bash(git pull:*), Bash(git add:*), Bash(git commit:*), Bash(git push:*), Bash(gh pr create:*), Bash(gh pr view:*), Bash(gh pr merge:*), Bash(npm run:*), Bash(npm test:*)
---

Take the current uncommitted work to a merged pull request. $ARGUMENTS

- Current branch: !`git branch --show-current`
- Changes: !`git status --short`

A Git workflow in `CLAUDE.md` wins where it differs from these steps.

1. **Branch.** On `main`: run `git pull --autostash`, then `git switch -c feat/<short-name>` or `fix/<short-name>`, which carries the changes along. Take the name from the user's words above, or from the diff. Already on a feature branch: stay on it.
2. **Commit.** Read the full diff first. Group the files into logical commits, each with a message that says what changed and why. Leave out secrets, `.env` files and files unrelated to the change, and tell the user which ones you left out.
3. **Checks.** Run every lint, test and build script the project's `package.json` has. Fix what fails and commit the fix. This step is done when all of them pass. If one still fails after a real attempt, stop before pushing and show its output.
4. **Push and PR.** Run `git push -u origin <branch>`, then `gh pr create` with a body written by the `pr` skill. If the branch already has a PR, the push updates it.
5. **Merge.** Run `gh pr merge --squash --delete-branch`, then `git switch main && git pull`. Skip this step when the user's words above say "PR only" or "don't merge".
6. **Finish.** Reply with the PR link, the commits, the checks that ran, and whether the PR is merged.

With no changes and nothing unpushed, say so and stop.
