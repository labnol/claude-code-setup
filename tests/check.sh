#!/usr/bin/env bash
# Check this repository before you push. GitHub runs it on each push and pull request.
#   1. Each shell script has correct syntax (and passes shellcheck, if it is installed).
#   2. The JSON files are valid.
#   3. vendor/ matches vendor/skill-lock.json, and the skill visibility list and the docs name only skills that exist.
#   4. The hook tests pass.
REPO="$(cd "$(dirname "$0")/.." && pwd)"
cd "$REPO" || exit 1
fails=0
fail() { echo "FAIL  $1"; fails=$((fails + 1)); }
scripts=(scripts/*.sh settings/*.sh settings/hooks/*.sh skills/done/*.sh tests/*.sh)

for s in "${scripts[@]}"; do bash -n "$s" || fail "syntax error in $s"; done
if command -v shellcheck >/dev/null; then
  shellcheck -S warning "${scripts[@]}" || fail "shellcheck found problems"
else
  echo "skip  shellcheck is not installed"
fi

for j in vendor/skill-lock.json settings/claude-settings.json; do
  jq empty "$j" 2>/dev/null || fail "$j is not valid JSON"
done

own="$(for d in skills/*/; do [ -f "$d/SKILL.md" ] && basename "$d"; done | sort)"
copied="$(for d in vendor/*/; do [ -f "$d/SKILL.md" ] && basename "$d"; done | sort)"
folders="$(printf '%s\n%s\n' "$own" "$copied" | sort)"
d="$(diff <(echo "$copied") <(jq -r '.skills | keys[]' vendor/skill-lock.json | sort))" \
  || fail "vendor/ and vendor/skill-lock.json do not match ('<' has no lock entry, '>' has no folder in vendor/):"$'\n'"$d"
d="$(diff <(echo "$own") <(sed -n 's/^| `\/\([^`]*\)` |.*/\1/p' SKILLS.md | sort))" \
  || fail "the table in SKILLS.md does not match skills/ ('<' has no row, '>' has no folder):"$'\n'"$d"
dup="$(echo "$folders" | uniq -d)"
[ -z "$dup" ] || fail "skills/ and vendor/ both have a skill with this name: $(echo "$dup" | tr '\n' ' ')"
for src in $(jq -r '.skills[].source' vendor/skill-lock.json | sort -u); do
  grep -q "^| \[$src\]" CREDITS.md || fail "CREDITS.md has no row for $src, a source in vendor/skill-lock.json"
done
gone="$(comm -23 <(jq -r '.skillOverrides | keys[]' settings/claude-settings.json | sort) <(echo "$folders"))"
[ -z "$gone" ] || fail "skillOverrides in settings/claude-settings.json lists skills that have no folder: $(echo "$gone" | tr '\n' ' ')"

for f in skills/*/SKILL.md vendor/*/SKILL.md; do
  name="$(sed -n '2,12s/^name:[[:space:]]*//p' "$f" | head -1)"
  [ -n "$name" ] || fail "$f has no name in its front matter"
done

for f in README.md WORKFLOW.md SKILLS.md; do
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
