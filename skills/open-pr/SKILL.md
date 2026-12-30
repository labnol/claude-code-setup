---
name: open-pr
description: Branch, commit, run checks, push and open a PR for the current uncommitted work.
argument-hint: "What the change is, or a branch name"
disable-model-invocation: true
allowed-tools: Bash(git status:*), Bash(git diff:*), Bash(git log:*), Bash(git branch:*), Bash(git switch:*), Bash(git pull:*), Bash(git add:*), Bash(git commit:*), Bash(git push:*), Bash(gh pr create:*), Bash(gh pr view:*), Bash(npm run:*), Bash(npm test:*)
---

Take the current uncommitted work to an open pull request. $ARGUMENTS

- Current branch: !`git branch --show-current`
- Changes: !`git status --short`

Treat this as a "PR only" request: do not merge. For the other steps, a Git workflow in `CLAUDE.md` wins where it differs.

1. **Branch.** On `main`: run `git pull --autostash`, then `git switch -c feat/<short-name>` or `fix/<short-name>`, which carries the changes along. Take the name from the user's words above, or from the diff. Already on a feature branch: stay on it.
2. **Commit.** Read the full diff first. Group the files into logical commits, each with a message that says what changed and why. Leave out secrets, `.env` files and files unrelated to the change, and tell the user which ones you left out.
3. **Checks.** Run every lint, test and build script the project's `package.json` has. Fix what fails and commit the fix. This step is done when all of them pass. If one still fails after a real attempt, stop before pushing and show its output.
4. **Push and PR.** Run `git push -u origin <branch>`, then `gh pr create` with a body written by the `pr` skill. If the branch already has a PR, the push updates it.
5. **Finish.** Reply with the PR link, the commits, and the checks that ran. The merge waits for the user's "merge".

With no changes and nothing unpushed, say so and stop.
