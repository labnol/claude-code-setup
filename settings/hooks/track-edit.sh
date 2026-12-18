#!/usr/bin/env bash
# PostToolUse hook for Edit|Write|MultiEdit|Bash.
# Records each JavaScript or TypeScript file that Claude changes, with an edit
# tool or a shell command, in one list for the main agent and one for each
# subagent. check-on-stop.sh reads the list.
# It never blocks Claude: it always exits 0.
input="$(cat)"
session="$(printf '%s' "$input" | jq -r '.session_id // empty' | tr -cd 'A-Za-z0-9_-')"
agent="$(printf '%s' "$input" | jq -r '.agent_id // empty' | tr -cd 'A-Za-z0-9_-')"
[ -n "$session" ] || exit 0
files="$(printf '%s' "$input" | bash "$(dirname "$0")/changed-files.sh" \
  | grep -E '\.(js|jsx|ts|tsx|mjs|cjs|mts|cts)$' | grep -vE '/(node_modules|dist|build)/')"
[ -n "$files" ] || exit 0
state="${TMPDIR:-/tmp}/claude-code-setup-edits"
mkdir -p "$state" 2>/dev/null || exit 0
printf '%s\n' "$files" >> "$state/$session.${agent:-main}"
exit 0
