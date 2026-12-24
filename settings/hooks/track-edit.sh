#!/usr/bin/env bash
# PostToolUse hook for Edit|Write|MultiEdit|Bash.
# Records each JavaScript, TypeScript, or Markdown docs file that Claude changes,
# with an edit tool or a shell command, in per-session lists for the main agent
# and each subagent. check-on-stop.sh reads those lists.
# It never blocks Claude: it always exits 0.
input="$(cat)"
session="$(printf '%s' "$input" | jq -r '.session_id // empty' | tr -cd 'A-Za-z0-9_-')"
agent="$(printf '%s' "$input" | jq -r '.agent_id // empty' | tr -cd 'A-Za-z0-9_-')"
[ -n "$session" ] || exit 0
changed="$(printf '%s' "$input" | bash "$(dirname "$0")/changed-files.sh" | grep -vE '/(node_modules|dist|build)/')"
[ -n "$changed" ] || exit 0
code_files="$(printf '%s\n' "$changed" | grep -E '\.(js|jsx|ts|tsx|mjs|cjs|mts|cts)$')"
doc_files="$(printf '%s\n' "$changed" | grep -E '\.(md|mdx)$')"
[ -n "$code_files" ] || [ -n "$doc_files" ] || exit 0
state="${TMPDIR:-/tmp}/claude-code-setup-edits"
mkdir -p "$state" 2>/dev/null || exit 0
[ -n "$code_files" ] && printf '%s\n' "$code_files" >> "$state/$session.${agent:-main}"
[ -n "$doc_files" ] && printf '%s\n' "$doc_files" >> "$state/$session.${agent:-main}.docs"
exit 0
