#!/usr/bin/env bash
# Finish /done after the worktree is gone: delete the branches named as arguments,
# update the main checkout, then end this Claude Code session.
# Run it only after check.sh said SAFE for these branches. A problem leaves the session open.
problem() { echo "WARNING: $1"; exit 1; }

for branch in "$@"; do
  git show-ref --verify --quiet "refs/heads/$branch" || continue
  git branch -D "$branch" || problem "could not delete the branch $branch"
done

main="$(git rev-parse --abbrev-ref origin/HEAD)"
if [ "$(git branch --show-current)" = "${main#origin/}" ] && [ -z "$(git status --porcelain --untracked-files=no)" ]; then
  git pull --quiet --ff-only || problem "could not update the main checkout"
fi

[ -n "$CLAUDE_PID" ] || problem "CLAUDE_PID is not set, so the session cannot be closed from here"
# Claude Code treats SIGTERM as a normal end of the session. A skill cannot type /exit.
kill -TERM "$CLAUDE_PID"
