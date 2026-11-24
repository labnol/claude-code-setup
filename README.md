# claude-skills

This repository holds our team's Claude Code skills and settings. It gives every developer the same setup on every Mac.

**New to the team or to Claude Code? Read [START-HERE.md](START-HERE.md) first.** It covers access, setup, our conventions, a first-week practice plan and the words used in these docs.

**Daily work:** [WORKFLOW.md](WORKFLOW.md) tells you which commands to use for each task.

## Cheat sheet

| I want to | Do this |
|---|---|
| Set up a new Mac | Follow [START-HERE.md](START-HERE.md). In short: `gh repo clone labnol/claude-skills ~/dotfiles/claude-skills`, then `~/dotfiles/claude-skills/setup.sh`, then restart Claude Code. |
| Move a Mac from the old setup | Tell Claude on that Mac: "Read ~/dotfiles/claude-skills/README.md and do the steps in 'Migrate a Mac that has the old setup'." Clone the repository first. |
| Check that a Mac is correct | `./doctor.sh` |
| Get the latest changes on a Mac | `cd ~/dotfiles/claude-skills && git pull && ./setup.sh` |
| Add a skill | Tell Claude "install the X skill". Claude puts it in this repository, links it, updates the tables and pushes. |
| See if skills have updates | `./update.sh`. It changes nothing. |
| Install the updates | `./update.sh --apply`, read the diff, then commit and push. |
| Add or turn off a plugin | Edit `settings/plugins.txt` or `settings/plugins-off.txt`, then run `./setup.sh`. |
| Update pstack | `claude plugin update pstack@cursor-plugins` |
| Find the right skill for a task | Read [WORKFLOW.md](WORKFLOW.md), or look in the tables in "Available skills" below. |

All commands run in `~/dotfiles/claude-skills`. Clone to exactly this path: the hooks look for their scripts there. You can run `setup.sh` and `link.sh` again at any time.

## How it works

There are three kinds of skills. Each kind comes from a different place.

| Kind | Where it lives | How it gets to each Mac |
|---|---|---|
| Skills in this repository | `~/dotfiles/claude-skills/<name>/`, linked into `~/.claude/skills/<name>` | `git pull`, then `./setup.sh` |
| Plugins | `~/.claude/plugins/`, installed from a marketplace | `./setup.sh` installs the plugins in `settings/plugins.txt` |
| Account skills | `~/.claude/skills/synced/` | Claude Code downloads them from your claude.ai account when you sign in. They can differ between people. |

The repository has these files:

| File | What it does |
|---|---|
| `setup.sh` | Runs `link.sh`, links the status line script, adds the hooks and permission rules, installs the TypeScript language server, installs and turns off plugins, and adds the MCP servers. It changes no other setting. |
| `link.sh` | Links each skill folder into `~/.claude/skills`. It removes links to skills that you deleted. It moves a real folder with the same name to `~/.claude/skills.bak/`. |
| `doctor.sh` | Checks that a Mac has the correct setup. It changes nothing. |
| `tests/check.sh` | Checks this repository: script syntax, the tables in this file against the folders and lists, and the hook tests. GitHub runs it on each push and pull request. |
| `update.sh` | Compares each skill in `skill-lock.json` with its upstream repository. With `--apply`, it copies the changes. |
| `skill-lock.json` | Records the upstream repository, path and version of each skill that came from GitHub. |
| `settings/statusline-command.sh` | The status line script. `~/.claude/statusline-command.sh` links to it. |
| `settings/plugins.txt` | The plugins to install on each Mac. |
| `settings/plugins-off.txt` | The plugins to turn off on each Mac. |
| `settings/mcp.txt` | The MCP servers to add on each Mac. |
| `settings/claude-settings.json` | The hooks and permission rules that `setup.sh` adds to `~/.claude/settings.json`. |
| `settings/hooks/format-on-edit.sh` | Formats each edited file with the project's Prettier or Biome. |
| `settings/hooks/track-edit.sh` | Records each JavaScript or TypeScript file that Claude or a subagent edits. |
| `settings/hooks/check-on-stop.sh` | Before Claude or a subagent ends its turn, checks the files that it edited: the type check, ESLint and the related tests (Vitest or Jest). If a check fails, Claude must fix it. A commit does not skip the check. |
| `START-HERE.md` | Access, setup and a first-week plan for new team members, safety rules and a glossary. |
| `WORKFLOW.md` | Which skills to use for each kind of task. |
| `templates/eslint/` | Starter `eslint.config.js` files for React, Apps Script and Node folders. Each extends `@labnol/js-config` and adds our workflow rules as warnings. `/setup-repo` copies them. |
| `templates/CODING_STANDARDS.md` | A starter coding standards file. Copy it into a repository, then edit it. `code-review` checks changes against it. |
| `AGENTS.md` | The rules that agents follow when they change this repository. `CLAUDE.md` loads it. |

## Migrate a Mac that has the old setup

**Most people can skip this section.** It is only for a Mac that used the old setup, from before 24 November 2026. New team members follow [START-HERE.md](START-HERE.md) instead.

Use this section once on each such Mac. On those Macs, skills came from `npx skills` and lived in `~/.agents/skills`. `setup.sh` does not remove the old files, so do these steps first.

<!--
Agents: do these steps in order. Show the user what you will delete before you delete it.
Never delete a skill, command or setting that is not in this repository: add it to
the repository first (see AGENTS.md). Report what you did at the end.
-->

### 1. Get the repository

```sh
gh repo clone labnol/claude-skills ~/dotfiles/claude-skills
```

If the folder already exists, run `git -C ~/dotfiles/claude-skills pull`.

### 2. Keep anything that is only on this Mac

1. List the skills in `~/.claude/skills` and `~/.agents/skills`. Do not include `~/.claude/skills/synced/`.
2. For each skill that is not in this repository, ask the user if they want to keep it. These old skills were removed or renamed on purpose, so do not add them back:

   | Old skill | What happened |
   |---|---|
   | `diagnose` | Renamed to `diagnosing-bugs`. |
   | `to-prd` | Renamed to `to-spec`. |
   | `to-issues` | Merged into `to-tickets`. |
   | `write-a-skill` | Replaced by `writing-for-agents`. |
   | `humanizer` | Removed. `ste80-humanizer` does the same job. |
   | `find-skills` | Removed. It uses `npx skills`. |
   | `frontend-design` | Moved to the `frontend-design` plugin. |
   | `caveman` | Removed. The `i-have-adhd` plugin replaces it. |
   | `zoom-out` | Removed. Upstream deleted it. Use `/pstack:how`. |
   | `grill-me` | Removed. Use `/grill-with-docs`, or say "grill me" to start `grilling`. |

3. List the files in `~/.claude/commands/`. `code-review.md` is now the `review-issues` skill, so it can go. For each other command, ask the user if they want to keep it. A command that they keep becomes a skill in this repository.
4. Compare `~/.claude/statusline-command.sh` with `settings/statusline-command.sh`. If they differ, show the user the difference. The copy in this repository has two bug fixes.

### 3. Remove the old files

Run these commands. Each one is safe if the file is not there.

```sh
# Old links to ~/.agents/skills, then the old npx copies
find ~/.claude/skills -maxdepth 1 -type l -lname '*/.agents/skills/*' -delete
rm -rf ~/.agents/skills ~/.agents/.skill-lock.json
rmdir ~/.agents 2>/dev/null || true

# The old /code-review command (now the review-issues skill)
rm -f ~/.claude/commands/code-review.md
rmdir ~/.claude/commands 2>/dev/null || true

# Leftovers from the GSD workflow
rm -f ~/.claude/hooks/gsd-workflow-guard.js ~/.claude/gsd-file-manifest.json
rmdir ~/.claude/hooks 2>/dev/null || true

# Old react-doctor copies for other agents
rm -rf ~/.cursor/skills/react-doctor ~/.gemini/skills/react-doctor ~/.codex/skills/react-doctor
```

Before you delete a GSD file, make sure that `~/.claude/settings.json` has no `hooks` entry that runs it.

### 4. Run the setup script

```sh
~/dotfiles/claude-skills/setup.sh
```

The script moves each real skill folder that has the same name as a skill here, such as `ste80-humanizer` or `react-doctor`, to `~/.claude/skills.bak/`. Compare each moved folder with the copy here. If they are the same, delete `~/.claude/skills.bak/`.

### 5. Remove the old plugins and marketplaces

```sh
claude plugin uninstall agent-skills@addy-agent-skills
claude plugin marketplace remove addy-agent-skills
claude plugin marketplace remove claude-code-plugins
claude plugin uninstall code-simplifier@claude-plugins-official
```

A command fails if the plugin or the marketplace is not there. That is not a problem. If Claude cannot run these commands because of a permission check, ask the user to run them.

### 6. Finish

1. Restart Claude Code.
2. Run `/pstack:setup-pstack` once to choose the models for pstack.
3. Run `./doctor.sh`.

## Check a Mac

```sh
cd ~/dotfiles/claude-skills && ./doctor.sh
```

`doctor.sh` changes nothing. It prints `PASS` or `FAIL` for each check, and it tells you how to fix a failure. It checks the skill links, the files from the old setup, the status line, the hooks, the permission rules, the plugins, the MCP servers, and whether your copy is behind GitHub.

Then type `/skills` in Claude Code. Each skill in "Skills in this repository" is there.

## Rules

Each rule has a reason. Read the reason before you break a rule.

- **Put new skills in this repository, not in `~/.claude/skills`.** A skill that is only in `~/.claude/skills` is on one Mac only.
- **Do not use `npx skills`.** It installs into `~/.agents/skills` and links from there, so the skill skips this repository. Ask Claude to install the skill, or copy the folder here yourself.
- **Edit a skill in this repository.** `~/.claude/skills/<name>` is only a link to the folder here. An edit through the link changes the file here, but you must still commit and push it.
- **Keep one skill for each job.** If two skills do the same job, Claude picks one of them at random. Each extra skill also uses context in every session. For this reason, we made these choices:
  - We uninstalled `agent-skills@addy-agent-skills`. Its 21 skills duplicate the mattpocock skills. `settings/plugins-off.txt` turns it off on a Mac that still has it.
  - We turned off the `mattpocock-skills` plugin. This repository already has those skills, so the plugin shows each one a second time. `settings/plugins-off.txt` turns it off.
  - We removed `humanizer`. `ste80-humanizer` does the same job and more.
  - We removed `find-skills`. It installs skills with `npx skills`.
  - `frontend-design` comes from the official plugin, not from this repository. The plugin has the newer version.
  - We removed `zoom-out` and `grill-me`. `/pstack:how` and `/grill-with-docs` do the same jobs.
  - We uninstalled `code-simplifier`. The built-in `/simplify` does the same job and follows the conventions of the repository.
- **Do not use a name that a skill already has.** A custom command in `~/.claude/commands/` hides a skill with the same name. For this reason, an old personal `/code-review` command is now the `review-issues` skill.
- **Hooks enforce what skills only suggest.** A skill can tell Claude to run the tests. A hook makes sure that the tests pass before Claude stops. Keep the hooks few and fast.
- **Claude cannot read or edit `.env` files, and it must ask before it edits lint, format, type or test config.** Agents sometimes turn off a rule instead of fixing the code. The rule covers `.env`, `.env.local`, `.env.development`, `.env.production`, `.env.staging` and `.env.test`. Claude can read `.env.example`.
- **Claude must ask before it edits a one-way door:** `firestore.rules`, `storage.rules`, `appsscript.json` and GitHub workflow files. A mistake there is hard to undo.
- **Change the shared setup through a pull request.** Everyone gets what is in this repository. GitHub runs `tests/check.sh` on each pull request. Ask a teammate to review a change to a hook, a rule or a plugin list before you merge it.
- **Do not copy all of `~/.claude/settings.json` here.** It holds paths and choices for one Mac. `setup.sh` sets only the status line, the hooks, the permission rules, the plugins and the MCP servers.
- **Read an update before you commit it.** Upstream repositories rename skills and make skills call other skills. For example, `grill-with-docs` now calls `grilling` and `domain-modeling`. If a skill calls a skill that is not installed, install that skill too.

## Troubleshooting

| Problem | Cause and fix |
|---|---|
| A new skill does not appear in Claude Code. | Restart Claude Code, or run `/skills`. If it still does not appear, look in `~/.claude/commands/` for a command with the same name. |
| The `ctx` bar turns amber or red. | It shows the tokens in the session. It turns amber at 100K and red at 150K, because Claude gets worse after about 100K tokens, whatever the window size. Start a fresh session or use `/clear`. |
| The status line is empty. | Make sure that `jq` is installed. Then run `bash -n ~/dotfiles/claude-skills/settings/statusline-command.sh` to find syntax errors. |
| `update.sh` says `GONE` for a skill. | The upstream repository renamed or removed the skill. Look in the upstream `CHANGELOG.md`. |
| A skill says that it calls another skill that you do not have. | Install the other skill from the same upstream repository. |
| Claude cannot install a plugin. | The auto mode permission check can block `claude plugin` commands. Run `./setup.sh` yourself, or type `! ./setup.sh` in Claude Code. |
| `setup.sh` prints `already installed or failed` for a plugin. | Run `claude plugin list` to see its state. |
| Claude keeps failing the check before it stops. | Read the errors in the session. Claude Code stops the hook after 8 blocks in a row. To turn the check off for a while, remove the `Stop` entry from `~/.claude/settings.json`. `./setup.sh` adds it again. |
| The checks do nothing in a repository. | The hook skips a package that has no `node_modules`. Run `npm install` in each package folder, and in each new worktree. The hook checks only files that Claude edited with its edit tools, not files changed with shell commands. |
| The type check is wrong for a project. | Add a `typecheck` script to `package.json`. The hook runs it instead of `tsc --noEmit`. |
| Claude needs a value from a `.env` file. | Claude cannot read `.env` files. Give it the value, or use a `.env.example` file with fake values. |

## Our workflow

[WORKFLOW.md](WORKFLOW.md) says which skills to use for each task. It covers new repositories, new add-ons, bugs, architecture, bottlenecks, reviews and handoffs. In short:

- The mattpocock skills are the only workflow: `/grill-with-docs`, `/to-spec`, `/to-tickets`, `/implement-spec`, `code-review`, `/retro`, and `diagnosing-bugs` for bugs.
- Use six pstack tools when a task needs them: `/pstack:how`, `/pstack:blast-radius`, `/pstack:benchmark-checklist`, `/pstack:create-verification-skill`, `/pstack:maintain-verification-skill` and `/pstack:no-comments`. Do not use `poteto-mode`.
- For bugs and slow code, first reproduce or measure. Then change the code. Then show that the change worked.

## Available skills

<!--
Agents: keep this section current. When you add, update, rename or remove a skill,
change its row in the same commit. Follow the rules in AGENTS.md.
-->

### Skills in this repository

| Skill | Source | What it does | When to use it |
|---|---|---|---|
| `code-review` | [mattpocock/skills](https://github.com/mattpocock/skills) | Reviews the changes since a commit, branch or tag. One subagent checks the coding standards of the repository. Another checks the code against the issue or spec. | You want a review of a branch, a PR or your current changes, or you say "review since X". |
| `codebase-design` | [mattpocock/skills](https://github.com/mattpocock/skills) | Gives a shared vocabulary for deep modules: module, interface, depth, seam, adapter. Other skills call it. | You design a module's interface, decide where a seam goes, or want code that is easier to test. |
| `composition-patterns` | [vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills) | Gives React composition patterns: compound components, context providers, explicit variants instead of many boolean props, and React 19 API changes. | You refactor a component with too many props, or design a reusable component. |
| `diagnosing-bugs` | [mattpocock/skills](https://github.com/mattpocock/skills) | Runs a fixed loop for hard bugs and slowdowns: reproduce, minimize, form a theory, add logs, fix, add a regression test. | You say "diagnose" or "debug this", or something is broken, throws an error or got slower. |
| `domain-modeling` | [mattpocock/skills](https://github.com/mattpocock/skills) | Builds the project's domain model in `GLOSSARY.md` and in ADRs. Other skills call it. | You discuss project terms, or write or edit a glossary entry or an ADR. |
| `firebase-security-rules-auditor` | [firebase/agent-skills](https://github.com/firebase/agent-skills) | Audits Firestore and Cloud Storage security rules for privilege escalation, role bypasses, create and update gaps, missing type and size checks, and ownership checks. | You change `firestore.rules` or `storage.rules`, or you want to review them. Say "audit the Firebase rules". |
| `grill-with-docs` | [mattpocock/skills](https://github.com/mattpocock/skills) | Asks you hard questions about a plan until each open decision has an answer, and writes the ADRs and the glossary as you decide. It runs `grilling` and `domain-modeling`. | You want to test a plan and record the decisions. Only you can start it: type `/grill-with-docs`. |
| `grilling` | [mattpocock/skills](https://github.com/mattpocock/skills) | Asks you hard questions about a plan, a decision or an idea. `grill-with-docs`, `triage` and `improve-codebase-architecture` call it. | You want to test your thinking, or you say "grill me". |
| `handoff` | [mattpocock/skills](https://github.com/mattpocock/skills) | Writes the conversation into a short document that another agent can continue from. | You want to continue the work in a new session. Only you can start it: type `/handoff`. |
| `implement` | [mattpocock/skills](https://github.com/mattpocock/skills) | Writes the code for a spec or a set of tickets. It uses `tdd` where it can and runs `code-review` at the end. | You have a spec or tickets and want the code. Only you can start it: type `/implement`. |
| `implement-spec` | [mattpocock/skills](https://github.com/mattpocock/skills) | Builds a whole spec: it runs one fresh subagent for each ticket, each in its own worktree, merges them onto one integration branch, then runs `code-review`. | You have a spec and tickets from `/to-spec` and `/to-tickets`. Only you can start it: type `/implement-spec`. |
| `improve-codebase-architecture` | [mattpocock/skills](https://github.com/mattpocock/skills) | Finds places where modules can become deeper, shows them in an HTML report, then asks you questions about the one you pick. | You want to improve the architecture. Only you can start it: type `/improve-codebase-architecture`. |
| `modern-web-guidance` | [GoogleChrome/modern-web-guidance](https://github.com/GoogleChrome/modern-web-guidance) | Finds the current best practice for a web platform feature in the guides from the Chrome team. It runs the `modern-web-guidance` npm package with `npx`. | You build or change HTML, CSS or client-side JavaScript. |
| `pr` | [mattpocock/skills](https://github.com/mattpocock/skills) | Writes the description of a pull request. | You open a PR or write a PR description. |
| `prototype` | [mattpocock/skills](https://github.com/mattpocock/skills) | Builds a throwaway prototype to answer a design question. `wayfinder` calls it. | You want to test whether some logic or a UI feels right before you build it. |
| `react-doctor` | [millionco/react-doctor](https://github.com/millionco/react-doctor) | Scans React code for lint, accessibility, bundle size and architecture problems. It runs the `react-doctor` npm package and includes a regression check. | You finish a feature or a bug fix in React code, or you type `/doctor`. |
| `research` | [mattpocock/skills](https://github.com/mattpocock/skills) | Researches a question from primary sources and saves the findings as a Markdown file in the repository. It can run as a background agent. | You want a topic researched, or facts about docs or an API collected. |
| `retro` | [mattpocock/skills](https://github.com/mattpocock/skills) | Reads the session logs and finds why the agent made mistakes. It suggests lint rules, checks, coding standards and docs for next time. | After a big feature, or a session with many mistakes. Only you can start it: type `/retro`. |
| `review-issues` | Ours | Reviews code for logic bugs, security problems, slow code and edge cases. It writes the findings to `issues.md`. | You want a list of problems to fix later. Only you can start it: type `/review-issues`. |
| `setup-repo` | Ours | Prepares a JavaScript repository for work with Claude Code: `@labnol/js-config` for lint and format, our workflow lint rules, Vitest, `CLAUDE.md`, `CODING_STANDARDS.md` and a verification skill. | Once per repository, before the first task. Only you can start it: type `/setup-repo`. |
| `setup-matt-pocock-skills` | [mattpocock/skills](https://github.com/mattpocock/skills) | Configures a repository for the mattpocock engineering skills: the issue tracker, the triage labels and the domain docs. | Once per repository, before the first use of the other engineering skills. Only you can start it. |
| `ste80-humanizer` | [Dodaios/ste80-humanizer](https://github.com/Dodaios/ste80-humanizer) | Removes 26 AI writing habits. Then it rewrites the text in a simplified form of ASD-STE100: short sentences, active voice, plain words. | You want text clearer, simpler or less robotic, or you ask for STE. |
| `tdd` | [mattpocock/skills](https://github.com/mattpocock/skills) | Runs a red, green loop. It uses `codebase-design` when the shape of an interface is unclear. | You want to build a feature or fix a bug test-first, or you want integration tests. |
| `to-spec` | [mattpocock/skills](https://github.com/mattpocock/skills) | Turns the current conversation into a spec (also called a PRD) and publishes it to the issue tracker. It asks no questions. | You want a spec from what you discussed. Only you can start it: type `/to-spec`. |
| `to-tickets` | [mattpocock/skills](https://github.com/mattpocock/skills) | Breaks a plan, a spec or the conversation into small tickets. Each ticket lists the tickets that block it. | You want implementation tickets from a plan. Only you can start it: type `/to-tickets`. |
| `triage` | [mattpocock/skills](https://github.com/mattpocock/skills) | Moves issues and outside PRs through a set of triage states. It verifies each claim and writes briefs that an agent can act on. | You review incoming issues or PRs. Only you can start it: type `/triage`. |
| `vercel-react-best-practices` | [vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills) | Gives the React and Next.js performance rules from Vercel Engineering. | You write, review or refactor React or Next.js code. |
| `wayfinder` | [mattpocock/skills](https://github.com/mattpocock/skills) | Plans work that is too large for one session as a map of decision tickets in the issue tracker. Then it settles the tickets one at a time. | You start a large piece of work with many open questions. Only you can start it: type `/wayfinder`. |
| `webapp-testing` | [anthropics/skills](https://github.com/anthropics/skills) | Tests a local web app with Python Playwright: it starts the dev server, clicks through the UI, takes screenshots and reads the browser console. | You want Claude to check the UI in a real browser. It needs Python Playwright: `python3 -m pip install playwright` and `python3 -m playwright install chromium`. |
| `writing-for-agents` | [mattpocock/skills](https://github.com/mattpocock/skills) | Gives rules for documents that agents read. | You create or edit a skill, `AGENTS.md` or `CLAUDE.md`. |

`skill-lock.json` records the source path and version of each skill that came from a GitHub repository. `update.sh` uses it.

### Plugins

Plugins install from a marketplace, not from this repository. `setup.sh` installs the plugins in `settings/plugins.txt` and turns off the plugins in `settings/plugins-off.txt`. Claude Code adds the plugin name before each skill, for example `/pstack:how`.

| Plugin | Source | What it does | When to use it |
|---|---|---|---|
| `claude-code-setup` | [anthropics/claude-plugins-official](https://github.com/anthropics/claude-plugins-official) | Looks at a codebase and recommends Claude Code hooks, subagents, skills, plugins and MCP servers. | You want to know which Claude Code features fit a project. |
| `i-have-adhd` | [ayghri/i-have-adhd](https://github.com/ayghri/i-have-adhd) | Shapes Claude's replies for easy reading: the next action first, numbered steps, the current step restated, no tangents, real time estimates. It stays on until you say "stop adhd mode". | Optional. Type `/i-have-adhd` at the start of a session if you like short, step-by-step answers. |
| `frontend-design` | [anthropics/claude-plugins-official](https://github.com/anthropics/claude-plugins-official) | Gives design rules for web pages and UI components that look finished and not generic. | You build a page, a component, a dashboard or a poster. |
| `security-guidance` | [anthropics/claude-plugins-official](https://github.com/anthropics/claude-plugins-official) | Warns about security problems in each edit, and reviews each diff for security issues. | It runs on its own. The diff review uses extra Opus calls. |
| `typescript-lsp` | [anthropics/claude-plugins-official](https://github.com/anthropics/claude-plugins-official) | Shows type errors to Claude after each edit, and lets it find real references to a symbol. Works for JavaScript too. | It runs on its own. It needs `typescript-language-server`, which `setup.sh` installs. |
| `chrome-devtools-mcp` | [ChromeDevTools/chrome-devtools-mcp](https://github.com/ChromeDevTools/chrome-devtools-mcp) | Lets Claude record performance traces, debug LCP and memory leaks, and read the console and network in Chrome. | You need to measure a slow page or debug the browser. By default, its performance tools send the trace URL to Google's CrUX API. |
| `insecure-defaults` | [trailofbits/skills](https://github.com/trailofbits/skills) | Audits a repository for insecure defaults: fallback secrets, default credentials, fail-open switches, weak crypto, permissive access and debug leakage. Each finding is checked by a second agent before it is reported. | Once per repository, and before a release. Type `/insecure-defaults:audit`. It runs many agents, so it uses a lot of tokens. |
| `pstack` | [cursor/plugins](https://github.com/cursor/plugins/tree/main/pstack), by Lauren Tan (poteto) | Gives 59 skills for careful engineering work. We use it only as a toolbox for six of them. | `/pstack:how` for unfamiliar code, `/pstack:blast-radius` before a change to shared code, `/pstack:benchmark-checklist` for speed numbers, `/pstack:create-verification-skill` once per repository, `/pstack:maintain-verification-skill` once a week, `/pstack:no-comments` for comment cleanup. See [WORKFLOW.md](WORKFLOW.md). |

Claude Code does not update `pstack` on its own. To update it, run `claude plugin update pstack@cursor-plugins` in a terminal.

After you install pstack on a Mac, run `/pstack:setup-pstack` once to choose its models.

### MCP servers

`setup.sh` adds the servers in `settings/mcp.txt` at user scope.

| Server | Source | What it does | When to use it |
|---|---|---|---|
| `socket-mcp` | [Socket](https://socket.dev) | Checks an npm package for malware and supply-chain risk. | Before Claude installs a new package. Tell Claude "check it with Socket first". |

### Skills from the claude.ai account

These skills are in `~/.claude/skills/synced/`. Claude Code syncs them from each person's claude.ai account on its own, so your list can differ from this one. They are not in this repository, so do not edit them here. In Claude Code, their names start with `anthropic-skills:`.

The account also adds plugin skills such as `engineering:code-review`, `engineering:debug` and `design:ux-copy`. They overlap with some skills here. They can only be turned off in claude.ai settings, not from this repository.

| Skill | Source | What it does | When to use it |
|---|---|---|---|
| `built-in-browser` | Anthropic | Explains how to use the browser pane in the Claude desktop app. | Before the first step that uses the built-in browser. |
| `chrome-browser` | Anthropic | Explains how to use Claude in Chrome, the browser extension. | Before the first step that uses the Chrome extension. |
| `computer-use` | Anthropic | Explains how to control desktop apps on your Mac. | You want Claude to do something in a desktop app or look at your screen. |
| `deep-research` | Anthropic | Researches a topic across many sources and writes a report. | You want a topic, market or set of options researched and compared. |
| `docs` | Anthropic | Makes editable documents that people can share and comment on. | You ask for a document, report, proposal, guide or other writing to keep. |
| `docx` | Anthropic | Reads, creates and edits Word files. | You name a Word or `.docx` file. |
| `google-workspace` | Anthropic | Creates and changes Google Docs, Sheets and Slides files. | You want a Google file in your Drive made or changed. |
| `import-memory` | Anthropic | Imports a memory export from another AI assistant. | You want to move memories from another assistant into Claude. |
| `morning` | Anthropic | Makes your morning brief as a page, or schedules it for weekdays. | You ask for your morning brief or type `/morning`. |
| `pdf` | Anthropic | Reads, merges, splits, fills and creates PDF files. | Any task with a PDF file. |
| `pptx` | Anthropic | Reads, creates and edits PowerPoint files. | You name a PowerPoint or `.pptx` file. |
| `skill-creator` | Anthropic | Creates and improves skills and measures how well they work. | You want to build, edit or test a skill. |
| `xlsx` | Anthropic | Reads, creates and edits spreadsheet files. | The task starts from a spreadsheet file or must produce one. |
