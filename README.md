# claude-code-setup

This repository gives everyone on the team the same Claude Code setup: skills, checks that run on their own, and safety rules.

## Set up your Mac

You need Claude Code, Git, Node, `jq` and the GitHub CLI (`gh`). The repository is private, so ask the owner for access first.

```sh
gh repo clone labnol/claude-code-setup ~/code/oss/claude-code-setup
~/code/oss/claude-code-setup/scripts/setup.sh
~/code/oss/claude-code-setup/scripts/doctor.sh
```

Use exactly this folder: the checks look for their scripts there. Each line from `doctor.sh` must say `PASS`. Then restart Claude Code and type `/pstack:setup-pstack` once.

To get updates, run this every week or so:

```sh
cd ~/code/oss/claude-code-setup && git pull && ./scripts/setup.sh
```

## Every day

Put a command at the start of your message.

| I want to | Type |
|---|---|
| Build a feature | `/grill-with-docs` |
| Fix a bug | Paste the bug report |
| Review my branch | `/code-review main` |
| Stop, or start a fresh session | `/handoff`, then `/clear` |
| Close a `claude -w` session after the merge | `/done` |
| Anything else | `/guide` and what you want to do |

`/guide` reads [WORKFLOW.md](WORKFLOW.md) and tells you the next step. That file has a short recipe for each kind of task. [SKILLS.md](SKILLS.md) lists the skills that we wrote. Type `/skills` to see every skill you have.

## Safety rules

- **Never paste secrets** such as passwords, API keys or tokens into Claude.
- **Read every change before you push it.** You are responsible for the code, not Claude.
- **When Claude asks before it deploys or deletes something**, check what it will do first.
- **Check new packages.** Before Claude installs an npm package, say "check it with Socket first".
- **When you're unsure, press `Esc`** and ask a teammate.

## Change the setup

Open Claude Code in this folder and ask. For example: "install the X skill", "turn off the Y plugin", "show the animate skill to Claude again" or "check for skill updates". Claude follows the rules in [AGENTS.md](AGENTS.md), runs the checks and pushes the change.

Put new skills here, not in `~/.claude/skills`. A skill that is only there is on one Mac only.

## Something is wrong

Run `./scripts/doctor.sh`. It changes nothing. It prints `PASS` or `FAIL` for each check and says how to fix a failure. If that doesn't help, open Claude Code in this folder and describe the problem.

## Licence

Our own files use the MIT licence in [LICENSE](LICENSE). The skills in `vendor/` come from other repositories and keep their own licences. [CREDITS.md](CREDITS.md) lists each source and its licence.
