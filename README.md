# claude-skills

This repository holds my Claude Code skills. It keeps the same skills on each of my Macs.

Each skill is a folder with a `SKILL.md` file in it. Claude Code reads skills from `~/.claude/skills`. The `link.sh` script makes a link there for each skill folder in this repository.

## Before you start

You must have the GitHub CLI (`gh`). You must sign in to a GitHub account that can read this private repository.

## Install the skills on a new Mac

1. Clone the repository:

   ```sh
   gh repo clone labnol/claude-skills ~/dotfiles/claude-skills
   ```

2. Link the skills:

   ```sh
   ~/dotfiles/claude-skills/link.sh
   ```

If `~/.claude/skills` already has a folder with the same name as a skill, the script moves that folder to `~/.claude/skills.bak/`. You can run the script again at any time.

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

## Get the changes on your other Macs

On each of your other Macs, run these commands:

```sh
cd ~/dotfiles/claude-skills
git pull
./link.sh
```

The `./link.sh` step is necessary only when the pull adds a new skill.

## Available skills

<!--
Agents: keep this section current. When you add, update, rename or remove a skill,
change its row in the same commit. Follow the rules in AGENTS.md.
-->

### Skills in this repository

| Skill | Source | What it does | When to use it |
|---|---|---|---|
| `caveman` | [mattpocock/skills](https://github.com/mattpocock/skills) | Makes replies very short. It drops filler words but keeps the technical facts. | You want fewer tokens, or you say "caveman mode" or "be brief". |
| `diagnose` | [mattpocock/skills](https://github.com/mattpocock/skills) | Runs a fixed loop for hard bugs: reproduce, minimize, form a theory, add logs, fix, add a regression test. | Something is broken, throws an error or got slower. |
| `find-skills` | [vercel-labs/skills](https://github.com/vercel-labs/skills) | Searches for skills that you can install. | You ask "is there a skill for X?" or want to add a new ability. |
| `frontend-design` | [anthropics/skills](https://github.com/anthropics/skills) | Gives design rules for web pages and UI components that look finished and not generic. | You build a page, a component, a dashboard or a poster. |
| `grill-me` | [mattpocock/skills](https://github.com/mattpocock/skills) | Asks you hard questions about a plan until each open decision has an answer. | You want to test a plan or a design before you build it. |
| `grill-with-docs` | [mattpocock/skills](https://github.com/mattpocock/skills) | Tests a plan against the project's domain terms. It updates `CONTEXT.md` and the ADRs as decisions are made. | You want to test a plan against the project's language and docs. |
| `humanizer` | [blader/humanizer](https://github.com/blader/humanizer) | Removes signs of AI writing, based on the Wikipedia guide "Signs of AI writing". | You want text to sound less like a machine wrote it. |
| `improve-codebase-architecture` | [mattpocock/skills](https://github.com/mattpocock/skills) | Finds refactoring opportunities. It uses `CONTEXT.md` and the decisions in `docs/adr/`. | You want to improve the architecture or make the code easier to test. |
| `react-doctor` | Unknown. It runs the `react-doctor` npm package. | Scans React code for problems. | You finish a change, a review or a bug fix in a React project. |
| `setup-matt-pocock-skills` | [mattpocock/skills](https://github.com/mattpocock/skills) | Adds an "Agent skills" block to `AGENTS.md` or `CLAUDE.md` and creates `docs/agents/`. | Before the first use of `to-issues`, `to-prd` or `triage` in a repository. |
| `ste80-humanizer` | [Dodaios/ste80-humanizer](https://github.com/Dodaios/ste80-humanizer) | Removes 26 AI writing habits. Then it rewrites the text in a simplified form of ASD-STE100: short sentences, active voice, plain words. | You want text clearer, simpler or less robotic, or you ask for STE. |
| `tdd` | [mattpocock/skills](https://github.com/mattpocock/skills) | Runs a red, green, refactor loop. | You want to build a feature or fix a bug test-first. |
| `to-issues` | [mattpocock/skills](https://github.com/mattpocock/skills) | Breaks a plan, spec or PRD into small issues in the project's issue tracker. | You want implementation tickets from a plan. |
| `to-prd` | [mattpocock/skills](https://github.com/mattpocock/skills) | Turns the current conversation into a PRD and publishes it to the issue tracker. | You want a PRD from what you discussed. |
| `triage` | [mattpocock/skills](https://github.com/mattpocock/skills) | Moves issues through a set of triage states. | You create, review or prepare issues, or you manage the issue workflow. |
| `vercel-react-best-practices` | [vercel-labs/agent-skills](https://github.com/vercel-labs/agent-skills) | Gives the React and Next.js performance rules from Vercel Engineering. | You write, review or refactor React or Next.js code. |
| `write-a-skill` | [mattpocock/skills](https://github.com/mattpocock/skills) | Creates a new skill with the correct structure and bundled files. | You want to write a new skill. |
| `zoom-out` | [mattpocock/skills](https://github.com/mattpocock/skills) | Gives a higher-level view of a part of the code. Only you can start it. Claude does not start it on its own. | You do not know a part of the code and want to see how it fits. Type `/zoom-out`. |

`skill-lock.json` records the exact source path and version of each skill that came from `npx skills`.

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
