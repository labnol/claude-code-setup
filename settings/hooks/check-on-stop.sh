#!/usr/bin/env bash
# Stop hook. Before Claude ends its turn, check the JavaScript and TypeScript
# files that changed in this git repository. For each package that holds a
# changed file, it runs the tools that the package has installed:
#   tsc --noEmit        if the package has typescript and a tsconfig.json
#   eslint <files>      if the package has eslint
#   vitest related      if the package has vitest
# If a check fails, it exits 2. Claude Code then shows the errors to Claude,
# and Claude must fix them before it can stop. Missing tools are skipped.
input="$(cat)"
cwd="$(printf '%s' "$input" | jq -r '.cwd // empty')"
[ -n "$cwd" ] && cd "$cwd" 2>/dev/null || exit 0
root="$(git rev-parse --show-toplevel 2>/dev/null)" || exit 0
cd "$root" || exit 0

# Changed and new files, relative to the repository root.
changed="$( { git diff --name-only HEAD 2>/dev/null; git ls-files --others --exclude-standard; } \
  | grep -E '\.(js|jsx|ts|tsx|mjs|cjs|mts|cts)$' | grep -vE '(^|/)(node_modules|dist|build)/' | sort -u)"
[ -n "$changed" ] || exit 0

fail=0
report=""
# Group changed files by their nearest package.json folder.
pkgs="$(while read -r f; do
  [ -f "$f" ] || continue
  d="$(dirname "$f")"
  while [ "$d" != "." ] && [ ! -f "$d/package.json" ]; do d="$(dirname "$d")"; done
  [ -f "$d/package.json" ] && printf '%s\n' "$d"
done <<< "$changed" | sort -u)"

for pkg in $pkgs; do
  bin="$root/$pkg/node_modules/.bin"
  files="$(printf '%s\n' "$changed" | while read -r f; do
    [ -f "$f" ] || continue
    if [ "$pkg" = "." ]; then
      printf '%s\n' "$f"
    elif [ "${f#"$pkg"/}" != "$f" ]; then
      printf '%s\n' "${f#"$pkg"/}"
    fi
  done)"
  [ -n "$files" ] || continue
  cd "$root/$pkg" || continue

  if [ -x "$bin/tsc" ] && [ -f tsconfig.json ]; then
    out="$("$bin/tsc" --noEmit -p tsconfig.json 2>&1)" || { fail=1; report+=$'\n'"== tsc --noEmit in $pkg"$'\n'"$(printf '%s' "$out" | head -40)"; }
  fi
  if [ -x "$bin/eslint" ]; then
    # shellcheck disable=SC2086
    out="$(printf '%s\n' "$files" | xargs "$bin/eslint" --no-warn-ignored 2>&1)" || { fail=1; report+=$'\n'"== eslint in $pkg"$'\n'"$(printf '%s' "$out" | head -40)"; }
  fi
  if [ -x "$bin/vitest" ]; then
    out="$(printf '%s\n' "$files" | xargs "$bin/vitest" related --run --passWithNoTests 2>&1)" || { fail=1; report+=$'\n'"== vitest related in $pkg"$'\n'"$(printf '%s' "$out" | tail -40)"; }
  fi
  cd "$root" || exit 0
done

if [ "$fail" = 1 ]; then
  printf 'Checks failed for the files you changed. Fix the code, not the check config, then finish.%s\n' "$report" >&2
  exit 2
fi
exit 0
