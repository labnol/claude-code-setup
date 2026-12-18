---
name: done
description: Delete a merged worktree and its branch, then close the session.
disable-model-invocation: true
allowed-tools: ExitWorktree, Bash(bash ~/code/oss/claude-code-setup/skills/done/check.sh), Bash(bash ~/code/oss/claude-code-setup/skills/done/close.sh *)
---

The user started this session with `claude -w` and the work is merged. Typing `/done` is their confirmation to delete the worktree and its branches, as long as the check below says `SAFE`.

The check:

!`bash ~/code/oss/claude-code-setup/skills/done/check.sh`

**`STOP`:** delete nothing. Tell the user the reason and the one step that fixes it, then end your turn. They type `/done` again when it is fixed.

**`SAFE`**, followed by the branches to delete:

1. Call `ExitWorktree` with `action: "remove"` and `discard_changes: true`. The flag is needed because the tool counts merged commits as unsaved work. If it removes nothing, report what it said and stop.
2. Tell the user in one line what was merged and that the session is closing. This is the last message they see.
3. Run `bash ~/code/oss/claude-code-setup/skills/done/close.sh` with the branches from the check as arguments. It deletes the branches that are left, updates the main checkout and ends this session. If the session is still open afterwards, give the user any warning it printed and ask them to type `/exit`.
