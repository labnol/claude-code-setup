# claude-skills

My Claude Code skills, synced across Macs.

## New Mac

```sh
gh repo clone labnol/claude-skills ~/dotfiles/claude-skills
~/dotfiles/claude-skills/link.sh
```

## Add or update a skill

Put the skill folder (with its `SKILL.md`) in this repo, run `./link.sh`, then commit and push.
On other Macs: `git pull && ./link.sh` (re-running link.sh is only needed when a skill is added).

Account skills from claude.ai live in `~/.claude/skills/synced/` and sync on their own; they are not in this repo.

## Sources

- `humanizer`: https://github.com/blader/humanizer
- `ste80-humanizer`: https://github.com/Dodaios/ste80-humanizer
- Skills installed with `npx skills` are listed in `skill-lock.json`.
