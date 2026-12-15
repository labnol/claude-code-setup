#!/usr/bin/env bash
# Prints the files that one tool call changed, one path per line. The
# PostToolUse hooks pipe their input to it.
#   Edit, Write, MultiEdit   the file that the tool wrote
#   Bash                     the files that git shows as changed and that were
#                            written while the command ran. It looks in the
#                            repository of the working folder and of each path
#                            that the command names.
# It misses a file that the same command also committed, a file outside a git
# repository, and a file that a background command writes later.
input="$(cat)"
file="$(printf '%s' "$input" | jq -r '.tool_input.file_path // empty')"
[ -z "$file" ] || { printf '%s\n' "$file"; exit 0; }
command="$(printf '%s' "$input" | jq -r '.tool_input.command // empty')"
cwd="$(printf '%s' "$input" | jq -r '.cwd // empty')"
[ -n "$command" ] && [ -d "$cwd" ] || exit 0

# File times have whole seconds, and the hook starts a moment after the command ends.
SLACK_S=2
ran_s="$(printf '%s' "$input" | jq -r '(.duration_ms // 0) / 1000 | ceil')"
START=$(( $(date +%s) - ran_s - SLACK_S ))
export START

{
  printf '%s\n' "$cwd"
  printf '%s\n' "$command" | grep -oE '(^|[;&|(])[[:space:]]*cd[[:space:]]+[^[:space:];&|)]+' | sed -E 's/.*cd[[:space:]]+//'
  printf '%s\n' "$command" | grep -oE "(^|[[:space:]=\"'(])(~|/)[A-Za-z0-9._/@+-]+" | sed -E 's/^[^~/]+//'
} | sort -u | while IFS= read -r p; do
  p="${p/#\~/$HOME}"
  case "$p" in /*) ;; *) p="$cwd/$p" ;; esac
  [ -d "$p" ] || p="${p%/*}"
  [ -d "$p" ] && git -C "$p" rev-parse --show-toplevel 2>/dev/null
done | sort -u | while IFS= read -r root; do
  # --no-optional-locks: do not hold the index lock while Claude runs its next git command
  git -C "$root" --no-optional-locks status --porcelain -z -uall --no-renames 2>/dev/null \
    | tr '\0' '\n' | cut -c4- \
    | ROOT="$root" perl -lne '$_ = "$ENV{ROOT}/$_"; print if -f $_ && (stat _)[9] >= $ENV{START}'
done
exit 0
