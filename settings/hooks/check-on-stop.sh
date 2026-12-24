#!/usr/bin/env bash
# Stop and SubagentStop hook. Before Claude or a subagent ends its turn, check
# the JavaScript, TypeScript, and Markdown docs files that it edited since the
# last check that passed. track-edit.sh records those files. Files that you
# changed yourself are not checked.
# For each package that holds an edited code file, it runs what the package has:
#   types   `npm run typecheck` if package.json has that script,
#           else `tsc --noEmit` if there is typescript and a tsconfig.json.
#           tsc checks the whole project, so only its errors in the edited
#           files count.
#   lint    eslint on the edited files
#   tests   `vitest related`, else `jest --findRelatedTests`, else `npm test`
#           when that script runs `node --test` (the whole suite: node has no related mode)
# For each package that holds an edited .md or .mdx file and defines `lint:docs`
# in package.json, it runs `npm run lint:docs`.
# If a check fails, it exits 2. Claude Code then shows the errors to Claude,
# and Claude must fix them before it can stop. A package without node_modules
# is skipped. Commits do not matter: a committed file is still checked.
input="$(cat)"
session="$(printf '%s' "$input" | jq -r '.session_id // empty' | tr -cd 'A-Za-z0-9_-')"
agent="$(printf '%s' "$input" | jq -r '.agent_id // empty' | tr -cd 'A-Za-z0-9_-')"
[ -n "$session" ] || exit 0
state="${TMPDIR:-/tmp}/claude-code-setup-edits"
list="$state/$session.${agent:-main}"
docs_list="$state/$session.${agent:-main}.docs"
find "$state" -type f -mtime +7 -delete 2>/dev/null
[ -s "$list" ] || [ -s "$docs_list" ] || exit 0

existing_files() {
  [ -s "$1" ] || return 0
  sort -u "$1" | while IFS= read -r f; do [ -f "$f" ] && printf '%s\n' "$f"; done
}

files="$(existing_files "$list")"
doc_files="$(existing_files "$docs_list")"
if [ -z "$files" ] && [ -z "$doc_files" ]; then
  rm -f "$list" "$docs_list"
  exit 0
fi

pkg_of() {
  local d
  d="$(dirname "$1")"
  while [ "$d" != "/" ] && [ ! -f "$d/package.json" ]; do d="$(dirname "$d")"; done
  [ -f "$d/package.json" ] && printf '%s\n' "$d"
}

fail=0
report=""
add() { fail=1; report+=$'\n'"== $1 in $2"$'\n'"$3"; }
# Keeps the tsc errors that start with the path of an edited file, with their indented detail lines.
own_errors() {
  REL="$(printf '%s\n' "${mine[@]#"$pkg"/}")" awk '
    BEGIN { n = split(ENVIRON["REL"], rel, "\n") }
    !/^[[:space:]]/ { keep = 0; for (i = 1; i <= n; i++) if (index($0, rel[i] "(") == 1) keep = 1 }
    keep'
}

if [ -n "$files" ]; then
  pkgs="$(printf '%s\n' "$files" | while IFS= read -r f; do pkg_of "$f"; done | sort -u)"
  while IFS= read -r pkg; do
    [ -n "$pkg" ] && [ -d "$pkg/node_modules" ] || continue
    bin="$pkg/node_modules/.bin"
    mine=()
    while IFS= read -r f; do
      [ "$(pkg_of "$f")" = "$pkg" ] && mine+=("$f")
    done <<< "$files"
    [ "${#mine[@]}" -gt 0 ] || continue
    cd "$pkg" || continue

    if jq -e '.scripts.typecheck' package.json >/dev/null 2>&1; then
      out="$(npm run --silent typecheck 2>&1)" || add "npm run typecheck" "$pkg" "$(printf '%s' "$out" | head -40)"
    elif [ -x "$bin/tsc" ] && [ -f tsconfig.json ]; then
      # --pretty false: one error per line, each starting with path(line,col)
      out="$("$bin/tsc" --noEmit --pretty false -p tsconfig.json 2>&1 | own_errors)"
      [ -z "$out" ] || add "tsc --noEmit" "$pkg" "$(printf '%s' "$out" | head -40)"
    fi

    if [ -x "$bin/eslint" ]; then
      flags=()
      # --no-warn-ignored exists only for the flat config (eslint.config.*).
      compgen -G "eslint.config.*" >/dev/null && flags+=(--no-warn-ignored)
      out="$("$bin/eslint" "${flags[@]}" "${mine[@]}" 2>&1)" || add "eslint" "$pkg" "$(printf '%s' "$out" | head -40)"
    fi

    if [ -x "$bin/vitest" ]; then
      out="$("$bin/vitest" related --run --passWithNoTests "${mine[@]}" 2>&1)" || add "vitest related" "$pkg" "$(printf '%s' "$out" | tail -40)"
    elif [ -x "$bin/jest" ]; then
      # Jest loads ES module tests only with this flag, as `npm test` passes it in those packages
      out="$(NODE_OPTIONS="$NODE_OPTIONS --experimental-vm-modules" "$bin/jest" --findRelatedTests --passWithNoTests "${mine[@]}" 2>&1)" || add "jest --findRelatedTests" "$pkg" "$(printf '%s' "$out" | tail -40)"
    elif jq -r '.scripts.test // ""' package.json | grep -Eq 'node( [^ ]+)* --test( |$)'; then
      # Only node's own runner: other test scripts may watch (react-scripts) or always fail (npm init's default)
      out="$(npm test --silent 2>&1)" || add "npm test" "$pkg" "$(printf '%s' "$out" | tail -40)"
    fi
  done <<< "$pkgs"
fi

if [ -n "$doc_files" ]; then
  doc_pkgs="$(printf '%s\n' "$doc_files" | while IFS= read -r f; do pkg_of "$f"; done | sort -u)"
  while IFS= read -r pkg; do
    [ -n "$pkg" ] && [ -d "$pkg/node_modules" ] || continue
    cd "$pkg" || continue
    if jq -e '.scripts["lint:docs"]' package.json >/dev/null 2>&1; then
      out="$(npm run --silent lint:docs 2>&1)" || add "npm run lint:docs" "$pkg" "$(printf '%s' "$out" | head -40)"
    fi
  done <<< "$doc_pkgs"
fi

if [ "$fail" = 1 ]; then
  printf 'Checks failed for the files you edited. Fix the code, not the check config, then finish.%s\n' "$report" >&2
  exit 2
fi
rm -f "$list" "$docs_list"
exit 0
