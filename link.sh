#!/usr/bin/env bash
# Link every skill in this repo into ~/.claude/skills.
# Safe to re-run. An existing real folder with the same name is moved to a backup first.
set -euo pipefail
REPO="$(cd "$(dirname "$0")" && pwd)"
DEST="$HOME/.claude/skills"
mkdir -p "$DEST"
for dir in "$REPO"/*/; do
  name="$(basename "$dir")"
  [ -f "$dir/SKILL.md" ] || continue
  target="$DEST/$name"
  if [ -L "$target" ]; then
    rm "$target"
  elif [ -e "$target" ]; then
    mkdir -p "$DEST.bak"
    mv "$target" "$DEST.bak/$name.$(date +%s)"
    echo "backed up existing $name to $DEST.bak/"
  fi
  ln -s "$REPO/$name" "$target"
  echo "linked $name"
done
