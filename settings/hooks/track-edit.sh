#!/usr/bin/env bash
# PostToolUse hook for Edit|Write|MultiEdit.
# Records each JavaScript or TypeScript file that Claude edits, in one list for
# the main agent and one for each subagent. check-on-stop.sh reads the list.
# It never blocks Claude: it always exits 0.
input="$(cat)"
file="$(printf '%s' "$input" | jq -r '.tool_input.file_path // empty')"
session="$(printf '%s' "$input" | jq -r '.session_id // empty' | tr -cd 'A-Za-z0-9_-')"
agent="$(printf '%s' "$input" | jq -r '.agent_id // empty' | tr -cd 'A-Za-z0-9_-')"
[ -n "$file" ] && [ -n "$session" ] || exit 0
case "$file" in
  *.js|*.jsx|*.ts|*.tsx|*.mjs|*.cjs|*.mts|*.cts) ;;
  *) exit 0 ;;
esac
case "$file" in */node_modules/*|*/dist/*|*/build/*) exit 0 ;; esac
state="${TMPDIR:-/tmp}/claude-skills-edits"
mkdir -p "$state" 2>/dev/null || exit 0
printf '%s\n' "$file" >> "$state/$session.${agent:-main}"
exit 0
