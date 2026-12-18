#!/usr/bin/env bash
# Link every skill in skills/ and vendor/ into ~/.claude/skills.
# Safe to re-run. An existing real folder with the same name is moved to a backup first.
# Links into this repo whose skill was deleted are removed.
set -euo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
DEST="$HOME/.claude/skills"
mkdir -p "$DEST"
for dir in "$REPO"/skills/*/ "$REPO"/vendor/*/; do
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
  ln -s "${dir%/}" "$target"
  echo "linked $name"
done
for link in "$DEST"/*; do
  [ -L "$link" ] || continue
  case "$(readlink "$link")" in
    "$REPO"/*) [ -e "$link" ] || { rm "$link"; echo "removed stale link $(basename "$link")"; } ;;
  esac
done
