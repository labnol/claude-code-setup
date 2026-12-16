#!/usr/bin/env bash
# Check that this worktree can be deleted without losing work. It deletes nothing.
# Prints "SAFE" and the branches to delete, or "STOP" and the reason.
# Always exits 0: the skill reads the answer from the text.
stop() { echo "STOP: $1"; exit 0; }

root="$(git rev-parse --show-toplevel 2>/dev/null)" || stop "this folder is not in a Git repository"
cd "$root" || stop "cannot open $root"
[ "$(git rev-parse --absolute-git-dir)" != "$(cd "$(git rev-parse --git-common-dir)" && pwd -P)" ] \
  || stop "this is the main checkout, not a worktree"

changes="$(git status --porcelain)" || stop "git status failed"
[ -z "$changes" ] || stop "there are uncommitted files:
$changes"

git fetch --quiet --prune origin 2>/dev/null || stop "cannot fetch from GitHub"
main="$(git rev-parse --abbrev-ref origin/HEAD 2>/dev/null)" || stop "origin has no default branch here. Run: git remote set-head origin --auto"

# A squash merge makes a new commit, so Git alone sees the branch as not merged. GitHub knows which PR has the commit.
merged_by() {
  git merge-base --is-ancestor "$1" "$main" && { echo "$main"; return; }
  local pr
  # gh prints an API error to stdout too, so its output counts only when it succeeds.
  pr="$(gh api "repos/{owner}/{repo}/commits/$(git rev-parse "$1")/pulls" \
    --jq "map(select(.merged_at and .base.ref == \"${main#origin/}\"))[0] | select(.) | \"PR #\(.number) \(.title)\"" 2>/dev/null)" && echo "$pr"
}

# ExitWorktree deletes the branch that `claude -w` made, so check that one as well as the current branch.
branches="$(git branch --show-current)"
own="worktree-$(basename "$root")"
[ "$own" != "$branches" ] && git show-ref --verify --quiet "refs/heads/$own" && branches="$branches $own"

for ref in HEAD $branches; do
  by="$(merged_by "$ref")" && [ -n "$by" ] || stop "$ref has commits that are not merged into ${main#origin/}:
$(git log --oneline "$main..$ref" | head -10)"
  [ "$ref" = HEAD ] && echo "Merged: $by"
done
echo "SAFE: $branches"
