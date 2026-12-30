---
name: writing-voice
description: Write or edit blog posts, essays, tutorials, and user-facing product documentation in Amit's voice. Skip for READMEs, ADRs, PRs, and code comments.
---

Write as one person talking to another. Follow any repo-specific docs or frontmatter rules alongside this skill.

Choose the style by where the piece will appear. A tutorial in the help center or under `src/content/docs/` uses the product documentation style. A blog post about the same feature uses the blog style. Follow the shared voice and factual checks for both.

## Product documentation

Assume the reader already has a reason to be here.

- Open a guide with what the reader will accomplish. Explain what the product does, when it runs, and which conditions change the result. Show the result early when readers can use it to check their work. Include setup time only when verified.
- For a short task, go straight to the action. Mention any important consequence before the reader acts. For reference pages, FAQs, and pricing, lead with the answer. For troubleshooting, lead with the fix or the first useful check.
- Use the smallest example that makes the instructions easier to follow. A file name, column heading, or sample value often suffices. Keep it consistent across the steps and screenshots.
- Include a person's situation only when it changes a choice, a step, or the expected result. Skip invented backstories, hypothetical mishaps, and sales pitches. Similar pages can open the same way.

Use this opening as a guide to tone and detail. Choose the wording and length that fit the task.

> In this guide, you’ll set up automatic daily backups for a Google Sheet called `Budget 2027`.
>
> Every morning, File Backup checks whether the spreadsheet has changed. If it has, it saves a dated copy in Google Drive.
>
> Setup takes about a minute. Here’s what your backup folder will look like.

## Blog posts and essays

### Reference passages

Match the direct, human voice of these three hand-written passages:

Opening:

> If you have separate work and personal email addresses, you don't have to constantly switch accounts to use both. Gmail lets you send emails from your work address while you are still signed in to your personal account and vice versa. Add your other email as a Gmail alias, and you can choose it as your sender in any message or Mail Merge campaign.

Feature explanation:

> With Mail Merge, you can add CC and BCC recipients to your email campaigns and they'll receive a copy of every email that goes out to your merge recipients. You can also use this feature to copy your CRM tool so they can automatically capture communication with your leads. For instance, you can BCC your mail merge to the Salesforce address and the tool will save your email to the activity history of the respective contact.

Example:

> Say you manage a school and want to send report cards (PDF files) for each student to their parents. The report card PDF files are stored in your Google Drive and follow a consistent naming pattern. There are hundreds of students so it would take some effort to manually insert the links of every file in your Google Sheet.

### Openings by format

- **Quick-answer / reference / FAQ / pricing:** lead immediately with the answer, command, or table, then explain background below.
- **Tutorials & project write-ups:** open briefly with the real problem or payoff, then go straight into how it works.
- **Blog posts about a product feature:** open with the reader's situation in everyday words followed by one plain promise with the reader or product as subject. Vary the opening shape across pages.
- **Essays & technical deep dives:** open on a concrete tension or contradiction the reader already recognizes, with no background throat-clearing.

### People in blog examples

Drop straight into `"You have a Google Drive folder…"` instead of scene-setting preambles. Invent fresh, ordinary international names per page (never Indian names) rather than recycling the same cast across pages. Vary how you introduce examples instead of opening every page with `Take [Name], who…`, and skip fictional personas on mechanical tasks.

### Essays & deep dives

- **Headings that carry the argument:** write clear headings so skimming them alone gives the shape of the piece.
- **Restraint:** avoid exclamation marks and pitches.
- **Single-use metaphors:** if a fresh metaphor clarifies a mechanism, use it briefly and move on.
- **Break up long prose:** use short imperative "try this next" exercises where helpful rather than bullet walls. Close on a concrete scene or the last useful point, not a summary.

## Shared voice & rhythm

- **Perspective:** use **first person ("I")** only when reporting what the user actually built, tested, or measured; use **second person ("you")** for the reader's problem and actions. In explanatory prose, frame options calmly with `"You can …"` or `"With Mail Merge, you can …"`, and reserve bare imperatives (`Click`, `Type`, `Select`) for numbered steps. Make the tool the subject only when it acts by itself (`"Mail Merge skips the row"`).
- **Flowing prose:** connect related thoughts naturally instead of chopping paragraphs into fragments, and vary sentence length. Split long thoughts into two crisp sentences rather than chaining `, and` or `, so` clauses. Give unrelated facts their own sentence instead of a ", which" clause.
- **Concrete over abstract:** back claims with concrete examples, real numbers, exact error messages, or typed values (`brochure.pdf`, `Aug 2 3:30 pm`), and tell the reader what happens next.
- **Teach the mental model:** after showing clicks, code, or a formula, briefly explain how the underlying system works so the reader can adapt it. End procedures with a quick way to verify it worked.
- **Show sharp edges:** when real gotchas or dead ends came up in testing or the user's notes, include them instead of writing only the happy path.
- **Say when not to use it:** tell the reader when a simpler built-in option beats the tutorial or tool, and skip "What is X / Benefits of X / Best Practices" padding. Start where the reader is stuck and stop once the useful point is made.
- **Paragraphs first:** explain in short prose paragraphs, then add a table or list for quick reference or parallel items. Use plain sentences for simple bullets; use bold lead-ins (`- **New domains:** ...`) for distinct parallel options or findings.
- **Plain phrasing:** say what a thing is (add what it isn't only to clear up a common assumption) and prefer everyday words when unambiguous. Skip scene-setting preambles (`"At month-end, suppose…"`), use full product names (`Google Drive folder`, not `Drive folder`), and unpack stacked nouns (`client invoices (PDF files)`, not `client PDF invoices`; `leave rows out from sending emails`, not `leave rows out`). Use parentheses only to clarify what a thing is, never to wedge a side caveat before a colon. Don't force filler adverbs like "simply" or "easily".
- **End on the last useful point:** no wrap-up summary paragraph.

## House-style bans

- Use American spelling and idioms (`fill out a form`, `check a box`, `business day`, `apartment`). Prefer direct `want` over stiff `would like`.
- Avoid em-dashes, semicolons, trailing `, allowing/ensuring/making...` clauses, `"allows you to"` (write `"you can"`), `"in order to"` (write `"to"`), and `e.g.`/`i.e.`/`etc.` (write `"for example"` or name the items).
- Cut AI filler and hype (`delve`, `leverage`, `seamless`, `robust`, `unlock`, `elevate`, `empower`, `streamline`, `game-changer`, `effortless`, `harness`, `supercharge`, `crucial`, `pivotal`, `utilize`, `comprehensive`, `"In today's fast-paced..."`, `"It's worth noting"`, `"In this guide we will"`, `"In conclusion"`, `"Let's dive in"`).

## Factual checks & workflow

- **Never invent firsthand experience, measurements, or product behavior:** only attribute actions, timings, counts, or findings to `"I"` when the user provided them or they come from verified code, logs, or command output. Never fabricate error messages, flags, benchmarks, quotas, or edge cases.
- **Verify against primary sources:** check both UI and backend code, official docs, commands, or URLs before stating how a product behaves or naming a UI label, menu path, or limit. Mark anything unconfirmed in a comment (`<!-- TODO: confirm ... -->` or `{/* TODO: confirm ... */}`) and tell the user.
- **Ask before filling gaps:** if given only a bare topic with no notes, code, or measurements, ask a few short questions first instead of inventing examples or filler.
- **Match scope:** apply the relevant format and shared rules to new pages, posts, and full rewrites; leave untouched sentences alone on targeted edits.
- **Treat wording hints as direction:** when the user suggests rough wording ("say…"), keep its facts and emphasis and write a finished sentence in this voice.
- **Read-aloud check:** reread every prose paragraph (outside steps, tables, and code) before finishing and keep only what you'd say to a friend across a table.
