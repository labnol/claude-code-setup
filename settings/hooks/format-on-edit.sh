#!/usr/bin/env bash
# PostToolUse hook for Edit|Write|MultiEdit.
# Formats the edited file with the project's own Biome or Prettier.
# It never blocks Claude: it exits 0 even when formatting fails.
input="$(cat)"
file="$(printf '%s' "$input" | jq -r '.tool_input.file_path // empty')"
[ -n "$file" ] && [ -f "$file" ] || exit 0
case "$file" in
  *.js|*.jsx|*.ts|*.tsx|*.mjs|*.cjs|*.mts|*.cts|*.json|*.css|*.scss|*.html|*.vue|*.svelte) ;;
  *) exit 0 ;;
esac
case "$file" in */node_modules/*|*/dist/*|*/build/*) exit 0 ;; esac

# Find the nearest folder with a package.json.
dir="$(dirname "$file")"
while [ "$dir" != "/" ] && [ ! -f "$dir/package.json" ]; do dir="$(dirname "$dir")"; done
[ -f "$dir/package.json" ] || exit 0
bin="$dir/node_modules/.bin"

if [ -x "$bin/biome" ] && { [ -f "$dir/biome.json" ] || [ -f "$dir/biome.jsonc" ]; }; then
  "$bin/biome" format --write "$file" >/dev/null 2>&1 || true
elif [ -x "$bin/prettier" ]; then
  "$bin/prettier" --write --log-level silent "$file" >/dev/null 2>&1 || true
fi
exit 0
