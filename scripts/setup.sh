#!/usr/bin/env bash
# Set up Claude Code on this Mac from this repository. Safe to re-run.
#   1. Link the skills (link.sh).
#   2. Link the status line script and set it in ~/.claude/settings.json.
#   3. Link settings/CLAUDE.md and settings/rules/ into ~/.claude. An existing file is moved to a backup first.
#   4. Add the hooks, permission rules and skill visibility in settings/claude-settings.json.
#   5. Install the TypeScript language server for the typescript-lsp plugin.
#   6. Install the plugins in settings/plugins.txt.
#   7. Turn off the plugins in settings/plugins-off.txt.
#   8. Add the MCP servers in settings/mcp.txt.
# Other settings in ~/.claude/settings.json stay as they are.
set -euo pipefail
REPO="$(cd "$(dirname "$0")/.." && pwd)"
CLAUDE="$HOME/.claude"

for tool in claude jq python3; do
  command -v "$tool" >/dev/null || { echo "Install $tool first."; exit 1; }
done

echo "== Skills"
"$REPO/scripts/link.sh" | grep -v '^linked' || true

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

echo "== Global instructions and rules"
mkdir -p "$CLAUDE/rules"
for src in "$REPO/settings/CLAUDE.md" "$REPO"/settings/rules/*.md; do
  [ -e "$src" ] || continue
  rel="${src#"$REPO/settings/"}"
  target="$CLAUDE/$rel"
  if [ -e "$target" ] && [ ! -L "$target" ]; then
    mv "$target" "$target.bak.$(date +%s)"
    echo "backed up the old $rel"
  fi
  ln -sfn "$src" "$target"
done
echo "CLAUDE.md and rules linked"

echo "== Hooks, permissions and skill visibility"
python3 - "$CLAUDE/settings.json" "$REPO/settings/claude-settings.json" "$REPO" <<'PY'
import json, os, sys
path, ours_path, repo = sys.argv[1], sys.argv[2], sys.argv[3]
settings = json.load(open(path)) if os.path.exists(path) else {}
ours = json.load(open(ours_path))
# Our hooks run from wherever this repository is, so put its path into each command.
# A hook that runs one of our scripts from any folder is an old copy of ours.
scripts = set()
for groups in ours.get("hooks", {}).values():
    for group in groups:
        for h in group["hooks"]:
            h["command"] = h["command"].replace("{repo}", repo)
            scripts.add(h["command"].split("/settings/hooks/")[1].strip('"'))
is_ours = lambda cmd: any(f"/settings/hooks/{s}" in cmd for s in scripts)
# Hooks: drop the old copies of our hooks, keep any other hooks, then add ours.
hooks = settings.setdefault("hooks", {})
for event, groups in ours.get("hooks", {}).items():
    kept = []
    for group in hooks.get(event, []):
        handlers = [h for h in group.get("hooks", []) if not is_ours(h.get("command", ""))]
        if handlers:
            kept.append({**group, "hooks": handlers})
    hooks[event] = kept + groups
# Permissions: add our rules to each list, keep the rules that are already there.
perms = settings.setdefault("permissions", {})
# Remove the rules that this repository used before and has since replaced.
for key, rules in ours.get("retired", {}).get("permissions", {}).items():
    if key in perms:
        perms[key] = [r for r in perms[key] if r not in rules]
for key, rules in ours.get("permissions", {}).items():
    current = perms.setdefault(key, [])
    current.extend(r for r in rules if r not in current)
# Skills: set the visibility of the skills that we list, keep the other overrides.
settings["skillOverrides"] = {**settings.get("skillOverrides", {}), **ours.get("skillOverrides", {})}
json.dump(settings, open(path, "w"), indent=2)
open(path, "a").write("\n")
PY
echo "hooks, permission rules and skill visibility set"

echo "== TypeScript language server"
if command -v typescript-language-server >/dev/null && command -v tsc >/dev/null; then
  echo "already installed"
elif command -v npm >/dev/null; then
  npm install -g typescript-language-server typescript >/dev/null 2>&1 \
    && echo "installed typescript-language-server and typescript" \
    || echo "could not install. Run: npm install -g typescript-language-server typescript"
else
  echo "npm not found. Install Node.js, then run: npm install -g typescript-language-server typescript"
fi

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

echo "== MCP servers"
grep -vE '^\s*(#|$)' "$REPO/settings/mcp.txt" | while read -r name transport url; do
  if claude mcp get "$name" >/dev/null 2>&1; then
    echo "already added: $name"
  elif claude mcp add --transport "$transport" "$name" --scope user "$url" >/dev/null 2>&1; then
    echo "added $name"
  else
    echo "could not add $name. Run: claude mcp add --transport $transport $name --scope user $url"
  fi
done

echo
echo "Done. Restart Claude Code. If pstack is new on this Mac, run /pstack:setup-pstack once."
