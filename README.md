# claude-skills

This repository holds my Claude Code skills and settings. It keeps the same setup on each of my Macs.

Each skill is a folder with a `SKILL.md` file in it. Claude Code reads skills from `~/.claude/skills`. The `link.sh` script makes a link there for each skill folder in this repository.

## Before you start

You must have these tools:

- Claude Code (`claude`).
- The GitHub CLI (`gh`). You must sign in to a GitHub account that can read this private repository.
- `jq`. The status line script uses it.

## Install on a new Mac

1. Clone the repository:

   ```sh
   gh repo clone labnol/claude-skills ~/dotfiles/claude-skills
   ```

2. Run the setup script:

   ```sh
   ~/dotfiles/claude-skills/setup.sh
   ```

3. Restart Claude Code.
4. Run `/pstack:setup-pstack` once to choose the models for pstack.

The setup script does these things:

1. It links each skill into `~/.claude/skills`.
2. It links `settings/statusline-command.sh` to `~/.claude/statusline-command.sh` and sets the status line in `~/.claude/settings.json`.
3. It installs the plugins in `settings/plugins.txt`.
4. It turns off the plugins in `settings/plugins-off.txt`.

The script does not change your other settings. If `~/.claude/skills` already has a folder with the same name as a skill, the script moves that folder to `~/.claude/skills.bak/`. You can run the script again at any time.

## Add or update a skill

1. Put the skill folder in `~/dotfiles/claude-skills`. The folder must contain a `SKILL.md` file.
2. Link the skill, then commit and push the change:

   ```sh
   cd ~/dotfiles/claude-skills
   ./link.sh
   git add -A
   git commit -m "Add my-skill"
   git push
   ```

## Update the skills

To see which skills changed upstream, run:

```sh
cd ~/dotfiles/claude-skills
./update.sh
```

The script changes nothing. To copy the changed skills, run `./update.sh --apply`. Then read the changes before you commit. An update can rename a skill or make it call a new skill.

## Get the changes on your other Macs

On each of your other Macs, run these commands:

```sh
cd ~/dotfiles/claude-skills
git pull
./setup.sh
```

The `./setup.sh` step is necessary only when the pull adds or removes a skill or a plugin.

## Available skills

<!--
Agents: keep this section current. When you add, update, rename or remove a skill,
change its row in the same commit. Follow the rules in AGENTS.md.
-->

### Skills in this repository

| Skill | Source | What it does | When to use it |
|---|---|---|---|
| `caveman` | [mattpocock/skills](https://github.com/mattpocock/skills). Removed upstream, so this copy gets no updates. | Makes replies very short. It drops filler words but keeps the technical facts. | You want fewer tokens, or you say "caveman mode" or "be brief". |
| `code-review` | [mattpocock/skills](https://github.com/mattpocock/skills) | Reviews the changes since a commit, branch or tag. One subagent checks the coding standards of the repository. Another checks the code against the issue or spec. | You want a review of a branch, a PR or your current changes, or you say "review since X". |
| `codebase-design` | [mattpocock/skills](https://github.com/mattpocock/skills) | Gives a shared vocabulary for deep modules: module, interface, depth, seam, adapter. Other skills call it. | You design a module's interface, decide where a seam goes, or want code that is easier to test. |
| `diagnosing-bugs` | [mattpocock/skills](https://github.com/mattpocock/skills) | Runs a fixed loop for hard bugs and slowdowns: reproduce, minimize, form a theory, add logs, fix, add a regression test. | You say "diagnose" or "debug this", or something is broken, throws an error or got slower. |
| `domain-modeling` | [mattpocock/skills](https://github.com/mattpocock/skills) | Builds the project's domain model in `GLOSSARY.md` and in ADRs. Other skills call it. | You discuss project terms, or write or edit a glossary entry or an ADR. |
| `grill-me` | [mattpocock/skills](https://github.com/mattpocock/skills) | Asks you hard questions about a plan until each open decision has an answer. It runs `grilling`. | You want to test a plan or a design before you build it. Only you can start it: type `/grill-me`. |
| `grill-with-docs` | [mattpocock/skills](https://github.com/mattpocock/skills) | Does the same as `grill-me` and also writes the ADRs and the glossary as you decide. It runs `grilling` and `domain-modeling`. | You want to test a plan and record the decisions. Only you can start it: type `/grill-with-docs`. |
| `grilling` | [mattpocock/skills](https://github.com/mattpocock/skills) | Asks you hard questions about a plan, a decision or an idea. `grill-me`, `grill-with-docs`, `triage` and `improve-codebase-architecture` call it. | You want to test your thinking, or you say "grill me". |
| `handoff` | [mattpocock/skills](https://github.com/mattpocock/skills) | Writes the conversation into a short document that another agent can continue from. | You want to continue the work in a new session. Only you can start it: type `/handoff`. |
| `implement` | [mattpocock/skills](https://github.com/mattpocock/skills) | Writes the code for a spec or a set of tickets. It uses `tdd` where it can and runs `code-review` at the end. | You have a spec or tickets and want the code. Only you can start it: type `/implement`. |
| `improve-codebase-architecture` | [mattpocock/skills](https://github.com/mattpocock/skills) | Finds places where modules can become deeper, shows them in an HTML report, then asks you questions about the one you pick. | You want to improve the architecture. Only you can start it: type `/improve-codebase-architecture`. |
| `pr` | [mattpocock/skills](https://github.com/mattpocock/skills) | Writes the description of a pull request. | You open a PR or write a PR description. |
| `prototype` | [mattpocock/skills](https://github.com/mattpocock/skills) | Builds a throwaway prototype to answer a design question. `wayfinder` calls it. | You want to test whether some logic or a UI feels right before you build it. |
| `react-doctor` | Unknown. It runs the `react-doctor` npm package. | Scans React code for problems. | You finish a change, a review or a bug fix in a React project. |
| `research` | [mattpocock/skills](https://github.com/mattpocock/skills) | Researches a question from primary sources and saves the findings as a Markdown file in the repository. It can run as a background agent. | You want a topic researched, or facts about docs or an API collected. |
| `review-issues` | Mine | Reviews code for logic bugs, security problems, slow code and edge cases. It writes the findings to `issues.md`. | You want a list of problems to fix later. Only you can start it: type `/review-issues`. |
| `setup-matt-pocock-skills` | [mattpocock/skills](https://github.com/mattpocock/skills) | Configures a repository for the mattpocock engineering skills: the issue tracker, the triage labels and the domain docs. | Once per repository, before the first use of the other engineering skills. Only you can start it. |
| `ste80-humanizer` | [Dodaios/ste80-humanizer](https://github.com/Dodaios/ste80-humanizer) | Removes 26 AI writing habits. Then it rewrites the text in a simplified form of ASD-STE100: short sentences, active voice, plain words. | You want text clearer, simpler or less robotic, or you ask for STE. |
| `tdd` | [mattpocock/skills](https://github.com/mattpocock/skills) | Runs a red, green loop. It uses `codebase-design` when the shape of an interface is unclear. | You want to build a feature or fix a bug test-first, or you want integration tests. |
| `to-spec` | [mattpocock/skills](https://github.com/mattpocock/skills) | Turns the current conversation into a spec (also called a PRD) and publishes it to the issue tracker. It asks no questions. | You want a spec from what you discussed. Only you can start it: type `/to-spec`. |
| `to-tickets` | [mattpocock/skills](https://github.com/mattpocock/skills) | Breaks a plan, a spec or the conversation into small tickets. Each ticket lists the tickets that block it. | You want implementation tickets from a plan. Only you can start it: type `/to-tickets`. |
| `triage` | [mattpocock/skills](https://github.com/mattpocock/skills) | Moves issues and outside PRs through a set of triage states. It verifies each claim and writes briefs that an agent can act on. | You review incoming issues or PRs. Only you can start it: type `/triage`. |
| `vercel-react-best-practices` | [vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills) | Gives the React and Next.js performance rules from Vercel Engineering. | You write, review or refactor React or Next.js code. |
| `wayfinder` | [mattpocock/skills](https://github.com/mattpocock/skills) | Plans work that is too large for one session as a map of decision tickets in the issue tracker. Then it settles the tickets one at a time. | You start a large piece of work with many open questions. Only you can start it: type `/wayfinder`. |
| `writing-for-agents` | [mattpocock/skills](https://github.com/mattpocock/skills) | Gives rules for documents that agents read. | You create or edit a skill, `AGENTS.md` or `CLAUDE.md`. |
| `zoom-out` | [mattpocock/skills](https://github.com/mattpocock/skills). Removed upstream, so this copy gets no updates. | Gives a higher-level view of a part of the code. | You do not know a part of the code and want to see how it fits. Only you can start it: type `/zoom-out`. |

`skill-lock.json` records the source path and version of each skill that came from a GitHub repository. `update.sh` uses it.

### Plugins

Plugins install from a marketplace, not from this repository. `setup.sh` installs the plugins in `settings/plugins.txt` and turns off the plugins in `settings/plugins-off.txt`. Claude Code adds the plugin name before each skill, for example `/pstack:poteto-mode`.

| Plugin | Source | What it does | When to use it |
|---|---|---|---|
| `frontend-design` | [anthropics/claude-plugins-official](https://github.com/anthropics/claude-plugins-official) | Gives design rules for web pages and UI components that look finished and not generic. | You build a page, a component, a dashboard or a poster. |
| `claude-code-setup` | [anthropics/claude-plugins-official](https://github.com/anthropics/claude-plugins-official) | Looks at a codebase and recommends Claude Code hooks, subagents, skills, plugins and MCP servers. | You want to know which Claude Code features fit a project. |
| `code-simplifier` | [anthropics/claude-plugins-official](https://github.com/anthropics/claude-plugins-official) | Makes recently changed code simpler and clearer, with the same behavior. | You finish a change and want it cleaned up. |
| `pstack` | [cursor/plugins](https://github.com/cursor/plugins/tree/main/pstack), by Lauren Tan (poteto) | Gives 59 skills for careful engineering work, with subagents and 23 principles. `poteto-mode` reads the task, picks a playbook and runs the other skills. | Start any task that needs rigor with `/pstack:poteto-mode`. Ask `/pstack:poteto-help` which skill fits. |

Claude Code does not update `pstack` on its own. To update it, run `claude plugin update pstack@cursor-plugins` in a terminal.

`settings/plugins-off.txt` turns off `agent-skills@addy-agent-skills`, because its skills duplicate the mattpocock skills in this repository.

### Skills from the claude.ai account

These skills are in `~/.claude/skills/synced/`. Claude Code syncs them from the account on its own. They are not in this repository, so do not edit them here. In Claude Code, their names start with `anthropic-skills:`.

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
