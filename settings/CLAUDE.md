# How I want code written

Follow the patterns already in the file and project over these defaults.

## Links in output

- Link every file path and URL in Markdown (keep paths raw inside fenced code blocks, shell commands, and diffs).
- **Editor (Cursor / VS Code):** workspace-relative path, e.g. `[search.css:12](src/styles/search.css#L12)` or `[README.md](../other-repo/README.md)`. Never `file://`.
- **Terminal:** `[filename](file:///absolute/path)`, with `:line` in the label and no fragment in the `file://` target.
- **URLs:** `[short descriptive label (domain)](https://...)`.

## Approach

- Make the smallest, simplest change that solves the request. Skip unrequested options, fallbacks, retries, telemetry, single-use helpers, or nearby refactors.
- If a fix needs a lot of code, stop and present the simplest version first along with what it gives up.
- **New code:** one job per file; put a new feature in its own folder with an `index.js` re-export, and reuse existing helpers in `utils/` and nearby folders.
- **Fixes:** edit the existing file in place, even a big one. Split existing large files only when asked.

## Git workflow (solo dev)

- Commit minor changes straight to `main` (typos, dependency bumps, small config edits, image/icon swaps). Everything else goes through a branch and PR.
- For a feature or fix:
  1. `git switch main && git pull`, then branch `feat/<short-name>` or `fix/<short-name>`.
  2. Commit in small logical steps, and decide when to ship by the kind of work:
     - Bug fixes: if a test failed before the fix and passes after it, ship without asking.
     - Features and UI: stop once with a screenshot and wait for "ship".
     - Always ask before releases, deploys, deleting data, or changing prices or user-facing wording.
     - When done, start the next `ready-for-agent` issue instead of asking what's next.
  3. On "ship" or a PR request, run the `code-review` skill against `main` first (use the issue, spec, or session request—don't ask for a spec; skip if already run on the latest code). For a small diff (under about 50 changed lines, one package, no new files), check it inline against the repo's standards and the request instead of running the skill. Fix and commit clear problems, re-run lint/tests, stop and ask for findings needing a decision, and list skipped findings in the final reply.
  4. Push, open a PR with `gh pr create` (what changed, why, how to test), wait for checks with `gh pr checks --watch --fail-fast` (stop on failure; skip if no CI), then `gh pr merge --squash --delete-branch` and `git switch main && git pull`.
- A PR always merges in the same step unless told "PR only" or "don't merge".
- Plain "ship" means steps 3 and 4, merge included (`/ship` is a separate skill that never merges).
- Never force-push `main`; ask before rewriting history on a branch with an open PR.
