#!/usr/bin/env bash
# PostToolUse hook for Edit|Write|MultiEdit|Bash.
# Formats each file that the tool call changed with the project's own Biome or
# Prettier. It never blocks Claude: it exits 0 even when formatting fails.
bash "$(dirname "$0")/changed-files.sh" | while IFS= read -r file; do
  [ -f "$file" ] || continue
  case "$file" in
    *.js|*.jsx|*.ts|*.tsx|*.mjs|*.cjs|*.mts|*.cts|*.json|*.css|*.scss|*.html|*.vue|*.svelte) ;;
    *) continue ;;
  esac
  case "$file" in */node_modules/*|*/dist/*|*/build/*) continue ;; esac

  # Find the nearest folder with a package.json.
  dir="$(dirname "$file")"
  while [ "$dir" != "/" ] && [ ! -f "$dir/package.json" ]; do dir="$(dirname "$dir")"; done
  [ -f "$dir/package.json" ] || continue
  bin="$dir/node_modules/.bin"

  if [ -x "$bin/biome" ] && { [ -f "$dir/biome.json" ] || [ -f "$dir/biome.jsonc" ]; }; then
    "$bin/biome" format --write "$file" >/dev/null 2>&1 || true
  elif [ -x "$bin/prettier" ]; then
    "$bin/prettier" --write --log-level silent "$file" >/dev/null 2>&1 || true
  fi
done
exit 0
