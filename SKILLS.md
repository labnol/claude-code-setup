# My skills

These are the skills I wrote. Most start only when you type their command at the start of a message. `/writing-voice` also loads on its own when you write or edit blog posts, essays, tutorials and product guides.

| Command | What it does | When to use it |
|---|---|---|
| `/done` | Checks that the work in a worktree is merged. Then it deletes the worktree and its branches, updates the main checkout and closes the session. It deletes nothing if the check fails. | You started with `claude -w` and the branch is merged. |
| `/gcloud-cleanup` | Finds container images, Cloud Run revisions, quiet Cloud Run services and old registry buckets that nothing uses in your Google Cloud projects. It deletes only what you approve, then offers a cleanup policy so images stop piling up. Most deletes are permanent. | Your Google Cloud storage grows. Add project names to check only those. |
| `/guide` | Reads `WORKFLOW.md` and the skill descriptions. Then it tells you the next command for your task, and why. | You don't know which command to use. Add what you want to do. |
| `/open-pr` | Takes your uncommitted work to a pull request. It makes a branch, commits, runs the lint, test and build scripts, pushes and opens the PR. It does not merge. | You finished a change and want a PR to review before the merge. |
| `/review-issues` | Reviews code for logic bugs, security problems, slow code and edge cases. It writes the findings to `issues.md`. | You want a list of problems to fix later. Add a folder name. |
| `/setup-repo` | Prepares a JavaScript repository: lint and format with `@labnol/js-config`, Vitest, `CLAUDE.md`, `CODING_STANDARDS.md` and a verification skill. It asks first and skips what is already there. | Once per repository, before the first task. |
| `/writing-voice` | Uses Amit's conversational style for blog posts and essays. Explains how a feature works and keeps useful context when editing product guides. Skips READMEs, ADRs, PRs and code comments. | You write or edit articles, tutorials or help pages. |

The skills in `vendor/` come from other repositories. `vendor/skill-lock.json` says where each one came from. Type `/skills` in Claude Code to see every skill you have.
