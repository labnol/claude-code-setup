#!/usr/bin/env bash
# Set up Claude Code on this Mac from this repository. Safe to re-run.
#   1. Link the skills (link.sh).
#   2. Link the status line script and set it in ~/.claude/settings.json.
#   3. Install the plugins in settings/plugins.txt.
#   4. Turn off the plugins in settings/plugins-off.txt.
# Other settings in ~/.claude/settings.json stay as they are.
set -euo pipefail
REPO="$(cd "$(dirname "$0")" && pwd)"
CLAUDE="$HOME/.claude"

for tool in claude jq python3; do
  command -v "$tool" >/dev/null || { echo "Install $tool first."; exit 1; }
done

echo "== Skills"
"$REPO/link.sh" | grep -v '^linked' || true

echo "== Status line"
target="$CLAUDE/statusline-command.sh"
if [ -e "$target" ] && [ ! -L "$target" ]; then
  mv "$target" "$target.bak.$(date +%s)"
  echo "backed up the old status line script"
fi
ln -sfn "$REPO/settings/statusline-command.sh" "$target"
python3 - "$CLAUDE/settings.json" <<'PY'
import json, os, sys
path = sys.argv[1]
settings = json.load(open(path)) if os.path.exists(path) else {}
settings["statusLine"] = {"type": "command", "command": "bash ~/.claude/statusline-command.sh"}
json.dump(settings, open(path, "w"), indent=2)
open(path, "a").write("\n")
PY
echo "status line set"

echo "== Plugins"
grep -vE '^\s*(#|$)' "$REPO/settings/plugins.txt" | while read -r plugin source; do
  if [ -n "${source:-}" ]; then
    claude plugin marketplace add "$source" >/dev/null 2>&1 || true
  fi
  if claude plugin install "$plugin" >/dev/null 2>&1; then
    echo "installed $plugin"
  else
    claude plugin enable "$plugin" >/dev/null 2>&1 || true
    echo "already installed or failed: $plugin (check with: claude plugin list)"
  fi
done
grep -vE '^\s*(#|$)' "$REPO/settings/plugins-off.txt" | while read -r plugin; do
  claude plugin disable "$plugin" >/dev/null 2>&1 && echo "turned off $plugin" || true
done

echo
echo "Done. Restart Claude Code. If pstack is new on this Mac, run /pstack:setup-pstack once."
