#!/usr/bin/env bash
# Check this repository before you push. GitHub runs it on each push and pull request.
#   1. Each shell script has correct syntax (and passes shellcheck, if it is installed).
#   2. The JSON files are valid.
#   3. SKILLS.md, skill-lock.json and the skill folders agree.
#   4. The hook tests pass.
REPO="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO" || exit 1
fails=0
fail() { echo "FAIL  $1"; fails=$((fails + 1)); }
scripts=(scripts/*.sh settings/*.sh settings/hooks/*.sh tests/*.sh)

for s in "${scripts[@]}"; do bash -n "$s" || fail "syntax error in $s"; done
if command -v shellcheck >/dev/null; then
  shellcheck -S warning "${scripts[@]}" || fail "shellcheck found problems"
else
  echo "skip  shellcheck is not installed"
fi

for j in skill-lock.json settings/claude-settings.json; do
  jq empty "$j" 2>/dev/null || fail "$j is not valid JSON"
done

folders="$(for d in skills/*/; do [ -f "$d/SKILL.md" ] && basename "$d"; done | sort)"
section() { awk -v start="$1" '$0 ~ start {on=1; next} on && /^###? / {on=0} on' SKILLS.md | sed -n 's/^| `\([^`]*\)` |.*/\1/p' | sort; }

d="$(diff <(echo "$folders") <(section '^## Skills in this repository'))" \
  || fail "the 'Skills in this repository' table in SKILLS.md does not match the skill folders ('<' has no row, '>' has no folder):"$'\n'"$d"

d="$(diff <(grep -vE '^[[:space:]]*(#|$)' settings/plugins.txt | sed 's/@.*//' | sort) <(section '^## Plugins'))" \
  || fail "the 'Plugins' table in SKILLS.md does not match settings/plugins.txt:"$'\n'"$d"

d="$(diff <(grep -vE '^[[:space:]]*(#|$)' settings/mcp.txt | awk '{print $1}' | sort) <(section '^## MCP servers'))" \
  || fail "the 'MCP servers' table in SKILLS.md does not match settings/mcp.txt:"$'\n'"$d"

gone="$(comm -23 <(jq -r '.skills | keys[]' skill-lock.json | sort) <(echo "$folders"))"
[ -z "$gone" ] || fail "skill-lock.json lists skills that have no folder: $(echo "$gone" | tr '\n' ' ')"

for d in $folders; do
  name="$(sed -n '2,12s/^name:[[:space:]]*//p' "skills/$d/SKILL.md" | head -1)"
  [ -n "$name" ] || fail "$d/SKILL.md has no name in its front matter"
done

for f in README.md SKILLS.md WORKFLOW.md START-HERE.md; do
  for cmd in $(grep -oE '`/[a-z][a-z0-9-]+`' "$f" | tr -d '`/' | sort -u); do
    case " $(echo $folders) init clear compact skills effort simplify doctor i-have-adhd morning command " in
      *" $cmd "*) ;;
      *) fail "$f names /$cmd, which is not a skill in this repository" ;;
    esac
  done
done

bash tests/hooks-test.sh || fail "hook tests"

echo
if [ "$fails" = 0 ]; then echo "All repository checks passed."; else echo "$fails check(s) failed."; exit 1; fi
