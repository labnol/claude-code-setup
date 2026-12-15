# Start here

Read this first if you are new to the team. It assumes you already use Claude Code, Git, Node and the GitHub CLI (`gh`), and that `jq` is installed.

## What this is

**This repository** gives everyone on the team the same Claude Code setup:

- **Skills:** ready-made instructions for common jobs, such as "fix a bug the careful way" or "plan a feature". You start most of them by typing a `/command`.
- **Checks that run on their own:** Claude must pass lint and tests before it can say "done".
- **Safety rules:** Claude cannot read `.env` files, and it must ask before it changes lint or test config.
- **A shared workflow:** [WORKFLOW.md](WORKFLOW.md) tells you which commands to use for each kind of task.

## 1. Get access

The skills repository is private. Ask the repository owner to add your GitHub account to `labnol/claude-skills`. Wait for the invite email, and accept it.

## 2. Set up your Mac

Copy these commands exactly. The folder must be `~/code/oss/claude-skills`, because the checks look for it there.

```sh
gh repo clone labnol/claude-skills ~/code/oss/claude-skills
~/code/oss/claude-skills/scripts/setup.sh
```

The script prints what it does. It is safe to run again at any time.

Then:

1. Run `~/code/oss/claude-skills/scripts/doctor.sh`. Each line must say `PASS`.
2. Quit Claude Code if it is open, and start it again.
3. Type `/pstack:setup-pstack` once, and accept the suggested choices.

To get updates later, run this every week or so:

```sh
cd ~/code/oss/claude-skills && git pull && ./scripts/setup.sh
```

## 3. Our conventions

- Start each task in a fresh session (`/clear`). Watch the `ctx` bar in the status line: when it turns amber (100K tokens), type `/handoff`, then `/clear`, and paste the path of the notes in your first message.
- A `/command` must be at the **start** of your message.
- Plugin commands start with the plugin name, for example `/pstack:how`.
- Type `/skills` to see every skill you have.

## 4. Practice in your first week

Do these in a real project, in this order. Each one takes less than an hour.

1. **Understand code.** Type `/pstack:how how does <some feature> work?`. Read the answer and ask follow-up questions.
2. **Fix a small bug.** Follow [3. Fix a bug](WORKFLOW.md#3-fix-a-bug) in WORKFLOW.md. Ask for proof that the fix works.
3. **Build a small feature.** Follow [A feature](WORKFLOW.md#a-feature) in WORKFLOW.md. Plan it in one session and build it in the next.

After that, use [WORKFLOW.md](WORKFLOW.md) for every task.

## Safety rules

- **Never paste secrets** such as passwords, API keys or tokens into Claude. If Claude needs a value from `.env`, give it a fake one, or ask a teammate.
- **Read every change before you push it.** You are responsible for the code, not Claude.
- **Don't let Claude push to `main`, deploy or delete data without asking you.** If it asks, check what it will do first.
- **Check new packages.** Before Claude installs an npm package, say "check it with Socket first".
- **When you're unsure, press `Esc`** and ask a teammate.

## Words you will see

| Word | Meaning |
|---|---|
| **Session** | One conversation with Claude. `/clear` starts a new one. |
| **Context** | Everything Claude remembers in this session. Claude gets worse after about 100K tokens of context. |
| **Token** | A small piece of text, about ¾ of a word. Claude's memory and cost are measured in tokens. |
| **Skill** | A set of instructions for one job. Some start on their own when they fit. Others start only when you type their `/command`. |
| **Plugin** | A package of skills and tools from outside, such as `pstack`. Its commands start with its name: `/pstack:how`. |
| **Hook** | A script that runs on its own at a fixed moment, for example "before Claude says done". |
| **MCP server** | A tool that Claude can use, such as Chrome DevTools or Socket. |
| **Subagent** | A helper that Claude starts for one part of a task. It has its own memory, so the main session stays small. |
| **Grilling** | Claude asks you questions about a plan until every decision is clear. |
| **Spec** (or PRD) | A document that says what to build: the problem, the user stories, what is in and out of scope. |
| **Ticket** | One small piece of work from a spec. A ticket can be blocked by other tickets. |
| **Vertical slice** | A ticket that goes through every layer (data, server, UI) and shows something you can see. |
| **Prototype** | Quick, throwaway code to try an idea before you build it properly. |
| **ADR** | Architecture Decision Record: a short file that says why a decision was made. |
| **`GLOSSARY.md`** | A project file that defines the words the project uses, so people and Claude use the same names. |
| **`CLAUDE.md`** | A project file that Claude reads at the start of every session. Keep it short. |
| **`CODING_STANDARDS.md`** | The project's code rules. The `code-review` skill checks changes against it. |
| **Lint rule** | An automatic check on the code, for example "no `useEffect` in feature code". |
| **Ratchet** | Start a new lint rule as a warning, then make it an error once the old code is fixed. |
| **TDD** | Test-driven development: write a failing test first, then the code that makes it pass. |
| **Verification** | Claude runs the app and shows proof, such as a screenshot, that a change works. |
| **Worktree** | A second copy of the repo on another git branch, so several changes can be built at once. |
| **One-way door** | A change that is hard to undo, such as a data migration or a security rule. Review these by hand. |
| **Deep module** | A module with a small, simple interface and a lot of logic inside it. Easy to use and to test. |
| **Retro** | A look back at a finished piece of work, to stop the same mistakes next time. |

## Where to go next

- [WORKFLOW.md](WORKFLOW.md): which commands to use for each task. Use this every day.
- [SKILLS.md](SKILLS.md): every skill, plugin and MCP server, and when to use each.
- [README.md](README.md): how this repository works, its rules and troubleshooting.
