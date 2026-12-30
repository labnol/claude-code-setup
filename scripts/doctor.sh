#!/usr/bin/env bash
# Check that this Mac has the correct setup. It changes nothing.
# Each line is PASS, WARN or FAIL. The exit code is 1 if a check fails.
REPO="$(cd "$(dirname "$0")/.." && pwd)"
CLAUDE="$HOME/.claude"
SETTINGS="$CLAUDE/settings.json"
fails=0
pass() { echo "PASS  $1"; }
warn() { echo "WARN  $1"; }
fail() { echo "FAIL  $1"; echo "      Fix: $2"; fails=$((fails + 1)); }
lines() { grep -vE '^[[:space:]]*(#|$)' "$1"; }

for tool in claude jq python3 git; do
  command -v "$tool" >/dev/null || fail "$tool is not installed" "install $tool"
done
command -v jq >/dev/null || exit 1

# Skills
missing=""
for dir in "$REPO"/skills/*/ "$REPO"/vendor/*/; do
  [ -f "$dir/SKILL.md" ] || continue
  name="$(basename "$dir")"
  [ "$(readlink "$CLAUDE/skills/$name" 2>/dev/null)" = "${dir%/}" ] || missing="$missing $name"
done
[ -z "$missing" ] && pass "each skill in this repository is linked" || fail "skills not linked:$missing" "./scripts/setup.sh"

broken="$(find "$CLAUDE/skills" -maxdepth 1 -type l ! -exec test -e {} \; -print 2>/dev/null)"
[ -z "$broken" ] && pass "no broken skill links" || fail "broken links: $(echo "$broken" | tr '\n' ' ')" "delete them, then run ./scripts/setup.sh"

old=""
# A link to ~/.claude/skills is fine: other agents read the same skills through it.
[ -e "$HOME/.agents/skills" ] && [ ! "$HOME/.agents/skills" -ef "$CLAUDE/skills" ] && old="$old ~/.agents/skills"
[ -e "$CLAUDE/commands/code-review.md" ] && old="$old ~/.claude/commands/code-review.md"
[ -n "$(find "$CLAUDE/skills" -maxdepth 1 -type l -lname '*/.agents/*' 2>/dev/null)" ] && old="$old links-to-.agents"
[ -z "$old" ] && pass "no leftover files from npx skills" || fail "leftover files:$old" "add each skill that you want to keep to this repository, then delete these files"

# Status line, global instructions, hooks and permission rules
[ "$(readlink "$CLAUDE/statusline-command.sh" 2>/dev/null)" = "$REPO/settings/statusline-command.sh" ] \
  && pass "status line links to this repository" || fail "status line does not link to this repository" "./scripts/setup.sh"
unlinked=""
for src in "$REPO/settings/CLAUDE.md" "$REPO"/settings/rules/*.md; do
  [ -e "$src" ] || continue
  rel="${src#"$REPO/settings/"}"
  [ "$(readlink "$CLAUDE/$rel" 2>/dev/null)" = "$src" ] || unlinked="$unlinked $rel"
done
[ -z "$unlinked" ] && pass "CLAUDE.md and the rules link to this repository" || fail "not linked to this repository:$unlinked" "./scripts/setup.sh"

if [ -f "$SETTINGS" ]; then
  want="$(jq -r --arg repo "$REPO" '.hooks | to_entries[] | .key as $e | .value[].hooks[].command | gsub("\\{repo\\}"; $repo) | "\($e)\t\(.)"' "$REPO/settings/claude-settings.json")"
  have="$(jq -r '.hooks // {} | to_entries[] | .key as $e | .value[].hooks[].command | "\($e)\t\(.)"' "$SETTINGS")"
  lost="$(comm -23 <(echo "$want" | sort -u) <(echo "$have" | sort -u))"
  [ -z "$lost" ] && pass "hooks are set" || fail "hooks not set: $(echo "$lost" | tr '\t\n' ' ;')" "./scripts/setup.sh"

  for key in deny ask; do
    lost="$(comm -23 <(jq -r ".permissions.${key}[]" "$REPO/settings/claude-settings.json" | sort -u) \
                     <(jq -r ".permissions.$key // [] | .[]" "$SETTINGS" | sort -u))"
    [ -z "$lost" ] && pass "permission rules are set ($key)" || fail "$key rules not set: $(echo "$lost" | tr '\n' ' ')" "./scripts/setup.sh"
  done
  lost="$(comm -23 <(jq -r '.skillOverrides | to_entries[] | "\(.key)=\(.value)"' "$REPO/settings/claude-settings.json" | sort) \
                   <(jq -r '.skillOverrides // {} | to_entries[] | "\(.key)=\(.value)"' "$SETTINGS" | sort))"
  [ -z "$lost" ] && pass "skill visibility is set" || fail "skill visibility not set: $(echo "$lost" | tr '\n' ' ')" "./scripts/setup.sh"
  stale="$(comm -12 <(jq -r '.retired.permissions // {} | .[] | .[]' "$REPO/settings/claude-settings.json" | sort -u) \
                    <(jq -r '.permissions // {} | .[] | arrays | .[]' "$SETTINGS" | sort -u))"
  [ -z "$stale" ] && pass "no retired permission rules" || fail "retired rules still set: $(echo "$stale" | tr '\n' ' ')" "./scripts/setup.sh"
else
  fail "$SETTINGS is missing" "./scripts/setup.sh"
fi

for script in "$REPO"/settings/hooks/*.sh; do
  [ -x "$script" ] || fail "$(basename "$script") is not executable" "chmod +x $script"
done

command -v typescript-language-server >/dev/null && pass "typescript-language-server is installed" \
  || fail "typescript-language-server is not installed" "npm install -g typescript-language-server typescript"

# Plugins and MCP servers
if command -v claude >/dev/null; then
  plugins="$(claude plugin list --json 2>/dev/null)"
  if [ -n "$plugins" ]; then
    while read -r plugin _; do
      [ "$(echo "$plugins" | jq -r --arg id "$plugin" '[.[] | select(.id == $id and .enabled)] | length')" != "0" ] \
        && pass "plugin on: $plugin" || fail "plugin missing or off: $plugin" "./scripts/setup.sh"
    done < <(lines "$REPO/settings/plugins.txt")
    while read -r plugin _; do
      [ "$(echo "$plugins" | jq -r --arg id "$plugin" '[.[] | select(.id == $id and .enabled)] | length')" = "0" ] \
        && pass "plugin not on: $plugin" || fail "plugin must be off: $plugin" "./scripts/setup.sh"
    done < <(lines "$REPO/settings/plugins-off.txt")
  else
    warn "could not read the plugin list (claude plugin list --json)"
  fi
  while read -r name _; do
    claude mcp get "$name" >/dev/null 2>&1 && pass "MCP server added: $name" || fail "MCP server missing: $name" "./scripts/setup.sh"
  done < <(lines "$REPO/settings/mcp.txt")
fi

# Is this copy current?
if git -C "$REPO" fetch -q origin 2>/dev/null; then
  behind="$(git -C "$REPO" rev-list --count HEAD..origin/main 2>/dev/null || echo 0)"
  [ "$behind" = "0" ] && pass "repository is up to date" || fail "repository is $behind commit(s) behind" "git pull && ./scripts/setup.sh"
else
  warn "could not reach GitHub to check for updates"
fi
[ -z "$(git -C "$REPO" status --porcelain)" ] || warn "this repository has changes that are not committed"

echo
if [ "$fails" = 0 ]; then echo "All checks passed."; else echo "$fails check(s) failed."; exit 1; fi
