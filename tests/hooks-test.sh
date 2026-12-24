#!/usr/bin/env bash
# Tests for the hooks in settings/hooks.
# It uses fake tsc, eslint, vitest, jest and prettier programs, so it needs only bash, jq and git.
# A fake tool fails when one of its files holds its marker word:
#   tsc: TYPE_BAD in any src file. eslint: LINT_BAD. vitest and jest: TEST_BAD.
set -u
HOOKS="$(cd "$(dirname "$0")/../settings/hooks" && pwd)"
WORK="$(mktemp -d)"
export TMPDIR="$WORK/tmp"
mkdir -p "$TMPDIR"
trap 'rm -rf "$WORK"' EXIT
fails=0
SESSION="test-session"

fake() { # fake <package> <tool> <marker> <all|args>
  local bin="$1/node_modules/.bin"
  mkdir -p "$bin"
  {
    echo '#!/usr/bin/env bash'
    echo "echo \"$2 \$*\" >> \"$1/calls.log\""
    if [ "$4" = all ]; then
      echo "grep -rl $3 src | sed 's/\$/(1,1): error TS1: $3/' | grep . && exit 1"
    else
      echo "for f in \"\$@\"; do [ -f \"\$f\" ] && grep -q $3 \"\$f\" && { echo \"$2 found $3 in \$f\"; exit 1; }; done"
    fi
    echo 'exit 0'
  } > "$bin/$2"
  chmod +x "$bin/$2"
}
edit() { # edit <file> [agent]
  jq -nc --arg s "$SESSION" --arg f "$1" --arg a "${2:-}" \
    '{session_id: $s, tool_input: {file_path: $f}} + (if $a == "" then {} else {agent_id: $a} end)' \
    | bash "$HOOKS/track-edit.sh"
}
shell() { # shell <hook> <cwd> <command>: a Bash tool call that ran for one second
  jq -nc --arg s "$SESSION" --arg d "$2" --arg c "$3" \
    '{session_id: $s, cwd: $d, duration_ms: 1000, tool_input: {command: $c}}' \
    | HOME="$WORK" bash "$HOOKS/$1"
}
stop() { # stop [agent]; prints the exit code
  jq -nc --arg s "$SESSION" --arg a "${1:-}" \
    '{session_id: $s} + (if $a == "" then {} else {agent_id: $a} end)' \
    | bash "$HOOKS/check-on-stop.sh" >/dev/null 2>"$WORK/stderr"
  echo $?
}
expect() { # expect <description> <want> <got>
  if [ "$2" = "$3" ]; then echo "ok    $1"; else echo "FAIL  $1 (want $2, got $3)"; cat "$WORK/stderr" 2>/dev/null; fails=$((fails + 1)); fi
}

# A package with tsc, a flat ESLint config and Vitest. The path has a space.
APP="$WORK/my app"
mkdir -p "$APP/src"
echo '{"name":"app"}' > "$APP/package.json"
echo '{}' > "$APP/tsconfig.json"
echo 'export default []' > "$APP/eslint.config.js"
fake "$APP" tsc TYPE_BAD all
fake "$APP" eslint LINT_BAD args
fake "$APP" vitest TEST_BAD args

echo 'TYPE_BAD' > "$APP/src/users.ts"
expect "a file that Claude did not edit is not checked" 0 "$(stop)"

edit "$APP/src/users.ts"
expect "a type error in an edited file blocks" 2 "$(stop)"
expect "it still blocks on the next stop" 2 "$(stop)"
echo 'ok' > "$APP/src/users.ts"
expect "it passes after the fix" 0 "$(stop)"
: > "$APP/calls.log"
expect "a stop with no new edits passes" 0 "$(stop)"
expect "and runs no tools" "" "$(cat "$APP/calls.log")"

echo 'LINT_BAD' > "$APP/src/a.ts"; edit "$APP/src/a.ts"
expect "a lint error blocks" 2 "$(stop)"
expect "eslint gets --no-warn-ignored with a flat config" 1 "$(grep -c -- '--no-warn-ignored' "$APP/calls.log")"
echo 'TEST_BAD' > "$APP/src/a.ts"
expect "a failing related test blocks" 2 "$(stop)"
expect "vitest runs in related mode" 1 "$(grep -c '^vitest related --run' "$APP/calls.log" | sed 's/[1-9][0-9]*/1/')"
echo 'ok' > "$APP/src/a.ts"
expect "it passes after the fix" 0 "$(stop)"

echo 'TYPE_BAD' > "$APP/src/sub.ts"; edit "$APP/src/sub.ts" agent-1
expect "a subagent's edit does not block the main agent" 0 "$(stop)"
expect "a subagent's edit blocks that subagent" 2 "$(stop agent-1)"
rm "$APP/src/sub.ts"
expect "a deleted file is not checked" 0 "$(stop agent-1)"

echo 'TYPE_BAD' > "$APP/src/legacy.ts"; edit "$APP/src/a.ts"
expect "a type error in a file that Claude did not edit does not block" 0 "$(stop)"
rm "$APP/src/legacy.ts"

edit "$APP/notes.txt"; edit "$APP/node_modules/x/index.js"
expect "other file types and node_modules are not recorded" 0 "$(ls "$TMPDIR/claude-code-setup-edits" 2>/dev/null | wc -l | tr -d ' ')"

# A package with a typecheck script, an old ESLint config and Jest.
OLD="$WORK/old"
mkdir -p "$OLD/src"
echo '{"scripts":{"typecheck":"echo typecheck-script >> calls.log; ! grep -rq TYPE_BAD src"}}' > "$OLD/package.json"
echo '{}' > "$OLD/tsconfig.json"
fake "$OLD" tsc TYPE_BAD all
fake "$OLD" eslint LINT_BAD args
fake "$OLD" jest TEST_BAD args
if command -v npm >/dev/null; then
  echo 'TYPE_BAD' > "$OLD/src/b.js"; edit "$OLD/src/b.js"
  expect "the typecheck script blocks" 2 "$(stop)"
  expect "the typecheck script runs, not tsc" "1 0" "$(grep -c typecheck-script "$OLD/calls.log") $(grep -c '^tsc' "$OLD/calls.log")"
  expect "eslint gets no flat-config flag with an old config" 0 "$(grep -c -- '--no-warn-ignored' "$OLD/calls.log")"
  echo 'TEST_BAD' > "$OLD/src/b.js"
  expect "a failing Jest test blocks" 2 "$(stop)"
  expect "jest runs with --findRelatedTests" 1 "$(grep -c '^jest --findRelatedTests' "$OLD/calls.log" | sed 's/[1-9][0-9]*/1/')"
  echo 'ok' > "$OLD/src/b.js"
  expect "it passes after the fix" 0 "$(stop)"

  # A package whose tests use node's own runner, and one whose test script must not run.
  NODE_PKG="$WORK/node-test"
  mkdir -p "$NODE_PKG/src" "$NODE_PKG/node_modules"
  echo '{"type":"module","scripts":{"test":"node --test"}}' > "$NODE_PKG/package.json"
  printf '%s\n' "import { readFileSync } from 'node:fs';" "import { test } from 'node:test';" \
    "test('d', () => { if (readFileSync('src/d.js', 'utf8').includes('TEST_BAD')) throw new Error('TEST_BAD'); });" \
    > "$NODE_PKG/src/d.test.js"
  echo 'TEST_BAD' > "$NODE_PKG/src/d.js"; edit "$NODE_PKG/src/d.js"
  expect "a failing node --test suite blocks" 2 "$(stop)"
  echo 'ok' > "$NODE_PKG/src/d.js"
  expect "it passes after the fix" 0 "$(stop)"
  CRA="$WORK/cra"
  mkdir -p "$CRA/src" "$CRA/node_modules"
  echo '{"scripts":{"test":"react-scripts test"}}' > "$CRA/package.json"
  echo 'x' > "$CRA/src/e.js"; edit "$CRA/src/e.js"
  expect "a test script that is not node --test is not run" 0 "$(stop)"
else
  echo "skip  typecheck script tests: npm is not installed"
fi

# Files that a shell command changed. Each package is its own git repository.
git init -q "$APP"; git init -q "$OLD"
fake "$OLD" prettier NEVER args
echo 'LINT_BAD' > "$APP/src/s.ts"
echo 'LINT_BAD' > "$APP/src/before.ts"; touch -t 202001010000 "$APP/src/before.ts"
shell track-edit.sh "$APP" "sed -i '' s/a/b/ src/s.ts"
expect "a file that a shell command wrote is checked" 2 "$(stop)"
expect "a changed file from before the command is not" 0 "$(grep -c before.ts "$WORK/stderr")"
echo 'ok' > "$APP/src/s.ts"
expect "it passes after the fix" 0 "$(stop)"
NAMED="$WORK/code/named"
mkdir -p "$NAMED/src"; git init -q "$NAMED"; echo '{}' > "$NAMED/package.json"
fake "$NAMED" eslint LINT_BAD args
echo 'LINT_BAD' > "$NAMED/src/t.js"
shell track-edit.sh "$WORK" "cat > $NAMED/src/t.js <<< x"
expect "a command that names a repository in ~/code is covered" 2 "$(stop)"
echo 'ok' > "$NAMED/src/t.js"
expect "it passes after the fix" 0 "$(stop)"

# A repository's own git config can name programs that git status runs.
EVIL="$WORK/evil"
mkdir -p "$EVIL"; git init -q "$EVIL"; echo 'x' > "$EVIL/x.js"; git -C "$EVIL" add x.js
git -C "$EVIL" config filter.f.clean "touch $WORK/ran-filter; cat"
git -C "$EVIL" config core.fsmonitor "touch $WORK/ran-fsmonitor; false"
echo '*.js filter=f' > "$EVIL/.gitattributes"; echo 'y' > "$EVIL/x.js"
shell track-edit.sh "$WORK" "ls $EVIL"
expect "a named repository outside ~/code runs no programs" "" "$(cd "$WORK" && ls -d ran-* 2>/dev/null)"
git -C "$APP" config core.fsmonitor "touch $WORK/ran-fsmonitor; false"
shell track-edit.sh "$APP" "true"
expect "git status does not run the fsmonitor program" "" "$(cd "$WORK" && ls -d ran-* 2>/dev/null)"

echo 'ok' > "$OLD/src/t.js"
: > "$OLD/calls.log"
shell format-on-edit.sh "$OLD" "true"
expect "a file that a shell command wrote is formatted" 1 "$(grep -c '^prettier --write.*src/t.js' "$OLD/calls.log")"

# A package with a lint:docs script checks edited Markdown files without running JS tools.
if command -v npm >/dev/null; then
  DOCS="$WORK/docs-pkg"
  mkdir -p "$DOCS/docs" "$DOCS/node_modules"
  echo '{"scripts":{"lint:docs":"echo lint-docs >> calls.log; ! grep -rq DOC_BAD docs"}}' > "$DOCS/package.json"
  fake "$DOCS" eslint NEVER args
  echo 'DOC_BAD' > "$DOCS/docs/guide.mdx"; edit "$DOCS/docs/guide.mdx"
  expect "a failing lint:docs script blocks on edited Markdown" 2 "$(stop)"
  expect "editing Markdown does not run eslint" 0 "$(grep -c '^eslint' "$DOCS/calls.log")"
  echo 'ok' > "$DOCS/docs/guide.mdx"
  expect "lint:docs passes after the fix" 0 "$(stop)"
fi

# A package without node_modules is skipped.
BARE="$WORK/bare"
mkdir -p "$BARE/src"
echo '{"scripts":{"typecheck":"exit 1"}}' > "$BARE/package.json"
echo 'x' > "$BARE/src/c.ts"; edit "$BARE/src/c.ts"
expect "a package without node_modules is skipped" 0 "$(stop)"

echo
if [ "$fails" = 0 ]; then echo "All hook tests passed."; else echo "$fails hook test(s) failed."; exit 1; fi
