# Agent instructions

This repository holds Claude Code skills. Each top-level folder with a `SKILL.md` file is one skill. `link.sh` links each skill into `~/.claude/skills`.

## On a Mac with the old setup

If `~/.agents/skills` or `~/.claude/commands/code-review.md` exists, this Mac has the old setup. Follow "Migrate a Mac that has the old setup" in `README.md` before you change anything else. Then run `./doctor.sh`.

## When you add, update, rename or remove a skill

1. Put the skill folder at the top level of this repository. Do not put it in `~/.claude/skills` or `~/.agents/skills`.
2. Run `./link.sh`. A removed skill leaves a broken link in `~/.claude/skills`. Delete that link.
3. Update the "Skills in this repository" table in `README.md`:
   - Keep one row for each skill folder. Keep the rows in alphabetical order.
   - **Source**: link to the upstream repository. If you do not know the source, write "Unknown".
   - **What it does**: one or two short sentences, based on the `description` in `SKILL.md`.
   - **When to use it**: the situations or phrases that start the skill. If the skill sets `disable-model-invocation: true`, say that only the user can start it.
4. If the skill came from a GitHub repository, add or update its entry in `skill-lock.json`: `source`, `sourceUrl`, `skillPath`, `skillFolderHash` (the git tree hash of the skill folder) and `updatedAt`. `update.sh` reads these entries. Do not install with `npx skills`. It writes to `~/.agents/skills`, not to this repository.
5. If the change affects a step in `WORKFLOW.md`, update that file too. For example, a renamed skill must be renamed there.
6. Commit the skill and the `README.md` change together. Then push.

## When you install or remove a plugin

Plugins are not in this repository. Add the plugin to `settings/plugins.txt`, or move it to `settings/plugins-off.txt` to turn it off. Add MCP servers to `settings/mcp.txt`. Update the "Plugins" table in `README.md`. Commit and push the change.

## Settings

`setup.sh` links `settings/statusline-command.sh`, sets the status line, and adds the hooks and permission rules in `settings/claude-settings.json`. It changes no other setting. To change a hook or a rule, edit `settings/claude-settings.json` or the scripts in `settings/hooks/`, then run `./setup.sh`. Test a hook script with sample JSON on stdin before you commit it. To remove a permission rule from every Mac, delete it from the list and add it to `retired` in `settings/claude-settings.json`. Do not copy all of `~/.claude/settings.json` into this repository: it holds paths and choices for one Mac.

## When you update skills

Run `./update.sh` to see which skills changed upstream. Run `./update.sh --apply` to copy them. Then read each changed `SKILL.md`. If a skill now calls another skill that is not installed, add that skill too. If a skill is gone upstream, look in the upstream changelog for a rename.

## When the account skills change

`~/.claude/skills/synced/*/manifest.json` lists the skills from the claude.ai account. If that list differs from the "Skills from the claude.ai account" table in `README.md`, update the table. Do not copy those skills into this repository.

## Before you commit

Run `tests/check.sh`. It must pass. It checks the script syntax, the `README.md` tables against the folders and lists, and the hooks. If you change a hook, add a case to `tests/hooks-test.sh`.

## Writing style

Write `README.md` in plain English: short sentences, active voice, no semicolons and no dashes. The `ste80-humanizer` skill describes this style.
