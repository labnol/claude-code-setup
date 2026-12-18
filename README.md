# Claude Code Setup for JavaScript Developers

A complete setup for [Claude Code](https://code.claude.com/docs), the AI coding agent from Anthropic. One script installs skills, hooks, safety rules and plugins on your Mac. A short workflow then tells you which command to type for each task.

It is built for JavaScript developers who work with Node, React and Google Apps Script. Fork it and make it your own.

## What you get

- **Skills for every step.** More than 50 Claude Code skills to plan, build, review and ship features, fix bugs, speed up slow code and clean up messy code. Six are our own. The rest come from Matt Pocock, Emil Kowalski, Vercel, Google, Jane Street and Anthropic.
- **Checks before Claude says "done".** Hooks format each file that Claude edits. Before Claude ends its turn, they run the type check, ESLint and the related tests on those files. If a check fails, Claude must fix the code.
- **Safety rules.** Claude cannot read `.env` files. It must ask before it deploys, publishes, force pushes, or edits lint, test or security rules config.
- **A workflow you can follow.** [WORKFLOW.md](WORKFLOW.md) has a short recipe for each kind of task. Type `/guide` and what you want to do, and Claude tells you the next command.
- **Smaller sessions.** Skills you rarely use are hidden from Claude, so they take no room in its context. You can still type them.
- **A health check.** `doctor.sh` checks your Mac and tells you how to fix each problem.

## Quick start

You need macOS, Claude Code, Git, Node, Python 3, `jq` and the GitHub CLI (`gh`). Clone the repository into any folder, then run the setup:

```sh
git clone https://github.com/labnol/claude-code-setup.git
cd claude-code-setup
./scripts/setup.sh
./scripts/doctor.sh
```

Each line from `doctor.sh` must say `PASS`. Then restart Claude Code and type `/pstack:setup-pstack` once.

`setup.sh` links the skills into `~/.claude/skills`. It adds the hooks, permission rules and skill visibility to `~/.claude/settings.json`, and leaves your other settings alone. It also installs eight plugins, one MCP server and the TypeScript language server. You can run it again at any time.

The hooks run from the folder that you cloned. If you move or rename that folder, run `./scripts/setup.sh` again from its new place.

To get updates, run this in the folder every week or so:

```sh
git pull && ./scripts/setup.sh
```

## Everyday commands

Put a command at the start of your message.

| I want to | Type |
|---|---|
| Build a feature | `/grill-with-docs` |
| Fix a bug | Paste the bug report |
| Review my branch | `/code-review main` |
| Stop, or start a fresh session | `/handoff`, then `/clear` |
| Close a `claude -w` session after the merge | `/done` |
| Anything else | `/guide` and what you want to do |

[SKILLS.md](SKILLS.md) lists the skills that we wrote. Type `/skills` in Claude Code to see every skill you have.

## What is inside

| Folder or file | What it holds |
|---|---|
| `skills/` | The skills that we wrote |
| `vendor/` | Skills copied from other repositories, as their authors wrote them. `update.sh` keeps them current. |
| `settings/` | The hooks, permission rules, plugin list and MCP server list |
| `scripts/` | `setup.sh`, `doctor.sh`, `update.sh` and `link.sh` |
| `templates/` | Starter ESLint configs and a `CODING_STANDARDS.md` for your projects |
| `WORKFLOW.md` | One short recipe for each kind of task |
| `AGENTS.md` | The rules that Claude follows when it changes this repository |

## Safety rules

- **Never paste secrets** such as passwords, API keys or tokens into Claude.
- **Read every change before you push it.** You are responsible for the code, not Claude.
- **When Claude asks before it deploys or deletes something**, check what it will do first.
- **Check new packages.** Before Claude installs an npm package, say "check it with Socket first".
- **When you are unsure, press `Esc`** and look at what Claude is doing.

## Make it your own

Fork the repository, then clone your fork instead. To change it, open Claude Code in the folder and ask. For example, say "install the X skill", "turn off the Y plugin", "show the animate skill to Claude again" or "check for skill updates". Claude follows the rules in [AGENTS.md](AGENTS.md), runs the checks and commits the change.

Put new skills in this repository, not in `~/.claude/skills`. A skill that lives only there is on one Mac only.

## Troubleshooting

Run `./scripts/doctor.sh`. It changes nothing. It prints `PASS` or `FAIL` for each check and says how to fix each failure. If that does not help, open Claude Code in this folder and describe the problem.

## Questions

**Does it work with other AI coding agents?** The skills use the `SKILL.md` format, which some other agents can read. The hooks, safety rules and setup scripts work with Claude Code only.

**Does it work on Linux or Windows?** It is built and tested on macOS only.

**Will it overwrite my Claude Code settings?** No. `setup.sh` adds its own hooks, rules and skill visibility, and keeps everything else in `~/.claude/settings.json`.

## Credits and licence

Our own files use the MIT licence in [LICENSE](LICENSE). The skills in `vendor/` keep the licences of their authors. [CREDITS.md](CREDITS.md) lists each source and its licence.
