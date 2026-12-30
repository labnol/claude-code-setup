# Agent instructions

This repository holds the team's Claude Code setup. Each folder in `skills/` or `vendor/` is one skill. `skills/` holds our own skills. `vendor/` holds the skills copied from other repositories, exactly as upstream has them. `scripts/setup.sh` applies everything to a Mac, and `scripts/doctor.sh` checks a Mac. Each script and hook says what it does in its header comment.

People read three files: `README.md`, `WORKFLOW.md` and `SKILLS.md`. Keep them short. Write them in plain English: short sentences, active voice, no semicolons and no dashes.

## When you add, update, rename or remove a skill

1. Put our own skill in `skills/` and a copied skill in `vendor/`, then run `./scripts/link.sh`. For our own skill, add a row to the table in `SKILLS.md`. Installing with `npx skills` writes to `~/.agents/skills` and skips this repository, so copy the folder here instead.
2. Keep the files in `vendor/` as upstream has them: `update.sh --apply` replaces the whole folder. For a copied skill, add or update its entry in `vendor/skill-lock.json`: `source`, `sourceUrl`, `skillPath`, `skillFolderHash` (the git tree hash of the skill folder) and `updatedAt`. `update.sh` reads these entries. Add the skill to its source's row in `CREDITS.md`. For a new source, check that its licence allows copies, then add a row and the full licence text.
3. Keep one skill for each job. When two skills do the same job, Claude picks one at random.
4. If people should type the skill and Claude should not start it, add it to `skillOverrides` in `settings/claude-settings.json` as `user-invocable-only`. When you rename or remove a skill, change its entry there.
5. If `WORKFLOW.md` names the skill, or the skill belongs in a recipe, update that file.
6. Commit, then push.

## When you update skills

Run `./scripts/update.sh` to see which skills changed upstream, and `./scripts/update.sh --apply` to copy them. Then read each changed `SKILL.md`. If a skill now calls another skill that is not installed, add that skill too. `GONE` means that upstream renamed or removed the skill: look in the upstream changelog.

## Plugins and MCP servers

They install from outside this repository. Add a plugin to `settings/plugins.txt` with a comment that says what it is for, or move it to `settings/plugins-off.txt` to turn it off. Add MCP servers to `settings/mcp.txt`. Then run `./scripts/setup.sh`.

## Settings and hooks

`setup.sh` sets only what `settings/claude-settings.json` lists, plus the status line. Leave the rest of `~/.claude/settings.json` out of this repository: it holds paths and choices for one Mac.

- To change a hook or a permission rule, edit `settings/claude-settings.json` or the scripts in `settings/hooks/`, then run `./scripts/setup.sh`.
- To remove a permission rule from every Mac, delete it from the list and add it to `retired`.
- When you change a hook, add a case to `tests/hooks-test.sh`.
- `settings/CLAUDE.md` and `settings/rules/` hold the global instructions and rules. `setup.sh` links them into `~/.claude`, so an edit on any Mac is an edit in this repository: commit and push it. `~/.claude/rules/pstack-models.md` stays out, because `/pstack:setup-pstack` writes it on each Mac. When you change the Git workflow in `settings/CLAUDE.md`, change `WORKFLOW.md` and `skills/open-pr/SKILL.md` to match.

## Before you commit

Run `tests/check.sh`. It must pass.

## When someone reports a problem

Run `./scripts/doctor.sh` first. It does not cover these:

- **A new skill does not appear.** Restart Claude Code. A command in `~/.claude/commands/` with the same name hides a skill.
- **`setup.sh` cannot install a plugin from inside Claude Code.** The auto mode check can block `claude plugin` commands. The user runs `! ./scripts/setup.sh`.
- **The stop hook checks nothing.** It skips a package that has no `node_modules`, and that includes each new worktree.
- **The type check is wrong for a project.** A `typecheck` script in `package.json` replaces `tsc --noEmit`, and it blocks on any failure.
- **The stop hook keeps blocking.** Claude Code stops it after 8 blocks in a row. To turn it off for a while, remove the `Stop` entry from `~/.claude/settings.json`. `setup.sh` adds it again.
- **The status line is empty.** Check that `jq` is installed, then run `bash -n settings/statusline-command.sh`.
- **A skill appears that is not in this repository.** Claude Code syncs skills from each person's claude.ai account into `~/.claude/skills/synced/`. Only claude.ai settings can turn those off.
