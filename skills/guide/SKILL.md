---
name: guide
description: Find the next step for a task in the team workflow.
argument-hint: "What you want to do"
disable-model-invocation: true
---

The user wants to: $ARGUMENTS

Read `~/code/oss/claude-code-setup/WORKFLOW.md` in full and match the task to one recipe. If the task is empty, or two recipes fit equally, ask one question to choose.

Then run `grep '^description:' ~/code/oss/claude-code-setup/skills/*/SKILL.md ~/code/oss/claude-code-setup/vendor/*/SKILL.md`. The folder name in each path is the skill's name. Look for a specialist skill that fits the task better than the recipe's plain step, such as `gestures` for a swipe. Claude cannot see many of these, so the user must type them. When no recipe and no skill fits, say so plainly.

Reply with:

1. **Next:** the command or sentence to type, in a code block. Copy it from the recipe, or start it with the specialist skill's `/name` when one fits. The user types it: most of these skills start only from a typed `/command` at the start of a message.
2. **Why:** one sentence.
3. **Then:** the later steps of the recipe, one line each.

Explain a term from the recipe in one sentence when the user asks what it means.

Done when the user can take the next step without opening the file.
