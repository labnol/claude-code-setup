# claude-skills

This repository holds our team's Claude Code skills and settings. It gives every developer the same setup on every Mac.

**New to the team or to Claude Code? Read [START-HERE.md](START-HERE.md) first.** It covers access, setup, our conventions, a first-week practice plan and the words used in these docs.

**Daily work:** [WORKFLOW.md](WORKFLOW.md) tells you which commands to use for each task. [SKILLS.md](SKILLS.md) lists every skill, plugin and MCP server.

## Cheat sheet

| I want to | Do this |
|---|---|
| Set up a new Mac | Follow [START-HERE.md](START-HERE.md). In short: `gh repo clone labnol/claude-skills ~/code/oss/claude-skills`, then `~/code/oss/claude-skills/scripts/setup.sh`, then restart Claude Code. |
| Check that a Mac is correct | `./scripts/doctor.sh`. It changes nothing. It prints `PASS` or `FAIL` for each check and says how to fix a failure. |
| Get the latest changes on a Mac | `cd ~/code/oss/claude-skills && git pull && ./scripts/setup.sh` |
| Add a skill | Tell Claude "install the X skill". Claude puts it in this repository, links it, updates the tables and pushes. |
| See if skills have updates | `./scripts/update.sh`. It changes nothing. |
| Install the updates | `./scripts/update.sh --apply`, read the diff, then commit and push. |
| Add or turn off a plugin | Edit `settings/plugins.txt` or `settings/plugins-off.txt`, then run `./scripts/setup.sh`. |
| Update pstack | `claude plugin update pstack@cursor-plugins` |
| Find the right skill for a task | Read [WORKFLOW.md](WORKFLOW.md), or look in [SKILLS.md](SKILLS.md). |

All commands run in `~/code/oss/claude-skills`. Clone to exactly this path: the hooks look for their scripts there. You can run `setup.sh` and `link.sh` again at any time.

## How it works

There are three kinds of skills. Each kind comes from a different place.

| Kind | Where it lives | How it gets to each Mac |
|---|---|---|
| Skills in this repository | `~/code/oss/claude-skills/skills/<name>/`, linked into `~/.claude/skills/<name>` | `git pull`, then `./scripts/setup.sh` |
| Plugins | `~/.claude/plugins/`, installed from a marketplace | `./scripts/setup.sh` installs the plugins in `settings/plugins.txt` |
| Account skills | `~/.claude/skills/synced/` | Claude Code downloads them from your claude.ai account when you sign in. They can differ between people. |

The repository has these files:

| File | What it does |
|---|---|
| `skills/<name>/` | One folder for each skill. `link.sh` links each one into `~/.claude/skills`. |
| `skill-lock.json` | Records the upstream repository, path and version of each skill that came from GitHub. |
| `scripts/setup.sh` | Runs `link.sh`, links the status line script, adds the hooks and permission rules, hides some skills from Claude, installs the TypeScript language server, installs and turns off plugins, and adds the MCP servers. It changes no other setting. |
| `scripts/link.sh` | Links each skill folder into `~/.claude/skills`. It removes links to skills that you deleted. It moves a real folder with the same name to `~/.claude/skills.bak/`. |
| `scripts/doctor.sh` | Checks that a Mac has the correct setup. It changes nothing. |
| `scripts/update.sh` | Compares each skill in `skill-lock.json` with its upstream repository. With `--apply`, it copies the changes. |
| `settings/claude-settings.json` | The hooks, the permission rules and the skill visibility that `setup.sh` adds to `~/.claude/settings.json`. `skillOverrides` lists the skills that we rarely use. Claude does not see them, so they take no room in a session. You can still type their names. To show one to Claude again, change its value to `on` and run `./scripts/setup.sh`. |
| `settings/hooks/changed-files.sh` | Lists the files that one tool call changed. For a shell command, these are the files that git shows as changed and that were written while the command ran. The two hooks below call it. |
| `settings/hooks/format-on-edit.sh` | Formats each changed file with the project's Prettier or Biome. |
| `settings/hooks/track-edit.sh` | Records each JavaScript or TypeScript file that Claude or a subagent changes, with an edit tool or a shell command. |
| `settings/hooks/check-on-stop.sh` | Before Claude or a subagent ends its turn, checks the files that it edited: the type check, ESLint and the related tests (Vitest or Jest). If a check fails, Claude must fix it. A commit does not skip the check. A `tsc` error in a file that Claude did not edit does not block. |
| `settings/statusline-command.sh` | The status line script. `~/.claude/statusline-command.sh` links to it. |
| `settings/plugins.txt` | The plugins to install on each Mac. |
| `settings/plugins-off.txt` | The plugins to turn off on each Mac. |
| `settings/mcp.txt` | The MCP servers to add on each Mac. |
| `templates/eslint/` | Starter `eslint.config.js` files for React, Apps Script and Node folders. Each extends `@labnol/js-config` and adds our workflow rules as warnings. `/setup-repo` copies them. |
| `templates/CODING_STANDARDS.md` | A starter coding standards file. Copy it into a repository, then edit it. `code-review` checks changes against it. |
| `tests/check.sh` | Checks this repository: script syntax, the tables in `SKILLS.md` against the folders and lists, and the hook tests. GitHub runs it on each push and pull request. |
| `tests/hooks-test.sh` | Runs each hook script on sample input. `tests/check.sh` runs it. |
| `AGENTS.md` | The rules that agents follow when they change this repository. `CLAUDE.md` loads it. |

## Rules

Each rule has a reason. Read the reason before you break a rule.

- **Put new skills in this repository, not in `~/.claude/skills`.** A skill that is only in `~/.claude/skills` is on one Mac only.
- **Do not use `npx skills`.** It installs into `~/.agents/skills` and links from there, so the skill skips this repository. Ask Claude to install the skill, or copy the folder into `skills/` yourself.
- **Edit a skill in this repository.** `~/.claude/skills/<name>` is only a link to the folder here. An edit through the link changes the file here, but you must still commit and push it.
- **Keep one skill for each job.** If two skills do the same job, Claude picks one of them at random. Each extra skill also uses context in every session. For this reason, `settings/plugins-off.txt` turns off three plugins. `agent-skills` and `mattpocock-skills` duplicate the mattpocock skills here. `code-simplifier` does the job of the built-in `/simplify`. `frontend-design` comes from the official plugin, not from this repository.
- **Do not use a name that a skill already has.** A custom command in `~/.claude/commands/` hides a skill with the same name.
- **Hooks enforce what skills only suggest.** A skill can tell Claude to run the tests. A hook makes sure that the tests pass before Claude stops. Keep the hooks few and fast.
- **Claude cannot read or edit `.env` files, and it must ask before it edits lint, format, type or test config.** Agents sometimes turn off a rule instead of fixing the code. The rule covers `.env`, `.env.local`, `.env.development`, `.env.production`, `.env.staging`, `.env.test` and `.env.*.local`. Claude can read `.env.example`.
- **Claude must ask before it edits a one-way door:** `firestore.rules`, `storage.rules`, `appsscript.json` and GitHub workflow files. A mistake there is hard to undo.
- **Claude must ask before it runs a command that is hard to undo:** `git push --force`, `git reset --hard`, `git clean`, `firebase deploy`, `clasp push`, `clasp deploy`, `npm run deploy` and `npm publish`. The `npx` forms count too. A long unattended run must not lose work or ship it by mistake.
- **Change the shared setup through a pull request.** Everyone gets what is in this repository. GitHub runs `tests/check.sh` on each pull request. Ask a teammate to review a change to a hook, a rule or a plugin list before you merge it.
- **Do not copy all of `~/.claude/settings.json` here.** It holds paths and choices for one Mac. `setup.sh` sets only the status line, the hooks, the permission rules, the skill visibility, the plugins and the MCP servers.
- **Read an update before you commit it.** Upstream repositories rename skills and make skills call other skills. For example, `grill-with-docs` now calls `grilling` and `domain-modeling`. If a skill calls a skill that is not installed, install that skill too.

## Troubleshooting

| Problem | Cause and fix |
|---|---|
| A new skill does not appear in Claude Code. | Restart Claude Code, or run `/skills`. If it still does not appear, look in `~/.claude/commands/` for a command with the same name. |
| The `ctx` bar turns amber or red. | It shows the tokens in the session. It turns amber at 100K and red at 150K, because Claude gets worse after about 100K tokens, whatever the window size. Start a fresh session or use `/clear`. |
| The status line is empty. | Make sure that `jq` is installed. Then run `bash -n ~/code/oss/claude-skills/settings/statusline-command.sh` to find syntax errors. |
| `update.sh` says `GONE` for a skill. | The upstream repository renamed or removed the skill. Look in the upstream `CHANGELOG.md`. |
| A skill says that it calls another skill that you do not have. | Install the other skill from the same upstream repository. |
| Claude cannot install a plugin. | The auto mode permission check can block `claude plugin` commands. Run `./scripts/setup.sh` yourself, or type `! ./scripts/setup.sh` in Claude Code. |
| `setup.sh` prints `already installed or failed` for a plugin. | Run `claude plugin list` to see its state. |
| Claude keeps failing the check before it stops. | Read the errors in the session. Claude Code stops the hook after 8 blocks in a row. To turn the check off for a while, remove the `Stop` entry from `~/.claude/settings.json`. `./scripts/setup.sh` adds it again. |
| The checks do nothing in a repository. | The hook skips a package that has no `node_modules`. Run `npm install` in each package folder, and in each new worktree. The hook checks only files that Claude changed. It finds a file that a shell command changed through git, so it misses a file outside a git repository and a file that the same command also committed. It looks only in the repository of the session and in repositories in `~/code`. |
| The type check is wrong for a project. | Add a `typecheck` script to `package.json`. The hook runs it instead of `tsc --noEmit`. |
| Claude needs a value from a `.env` file. | Claude cannot read `.env` files. Give it the value, or use a `.env.example` file with fake values. |
