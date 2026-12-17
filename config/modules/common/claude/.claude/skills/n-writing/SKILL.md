---
name: n-writing
description: Covers how to write text someone else will read - what to say and leave out, the user's voice, how a draft is handed to the user, and the formatting each destination takes. Use when drafting a chat or Slack message, an email, a ticket or a comment on one, a pull request description or a reply to a reviewer, a report or document, or instructions for an agent (CLAUDE.md, skill, command, brief).
---
Every text draws on its reader's time and attention. It should carry what that reader needs in order to act or understand, and be short enough to be read in full: less detail that is actually read beats more detail that gets skipped.

## Before drafting

- **Finish the research first.** A draft written while checks are still pending is usually invalidated by what they turn up. If the research needs things from the user (a query they run, a check, an answer), ask for all of them in one batch, then write once.
- **Settle open questions with the user first.** A message drafted while the topic is still being cleared up between you will be wrong.
- **Know the reader:** who they are, what they already know, and what they will do with the text.

## What to say

- **Only what this reader needs, here.** For each line, ask whether the reader needs it to act or understand. Move the rest to where it belongs (a commit message, the ticket, a later follow-up) or drop it.
- **Say it plainly.** What is wrong and what the right value is, in the present tense while it is still happening, with concrete figures and dates ("on the 14th", not "tomorrow"), in terms the reader already uses.
- **Say who does what.** For readers outside the work, every sentence names its actor, and new behaviour is contrasted with today's.
- **Informing is not asking.** Something the reader may want to act on is information you give, with an offer of more detail. Ask only for what actually blocks the work, and ask them to confirm a fact rather than state a preference. Don't prescribe their work.
- **What can simply be fixed is not a decision for them.** Fix it and tell them. Optional changes are offered as follow-ups for them to prioritize.
- **One subject per message.** A large unrelated problem found along the way is not raised through this text; tell the user, who decides where it goes.
- **Effort is not a delivery date.** Give effort as effort and leave dates to the user. "Three days of work" next to "ready to start" reads as "done in three days", which ignores everything else on their plate.
- **A short message with the decisions** beats a document, when either would do.

## Voice

Text that goes out under the user's name speaks as the user, who answers for the work and its outcomes.

- **Impersonal by preference:** "The cause was found", "A fix is in progress". It reads as modest and trustworthy.
- **"I"** where the impersonal form is awkward, where the sentence is about the user personally ("I can walk you through it"), or where they speak as the one responsible ("I'm preparing a fix").
- **Never "we"** meaning the user and you. "We" is right only when it means the team or the company.
- A plain subject is already impersonal ("the server rejects the change"); don't force a stilted passive where one works.

## Handing a draft to the user

- **Show the exact text.** It is sent only on the user's go-ahead for that version; agreeing to "ask them" approves the asking, not a message they haven't read.
- **In a fenced code block, with its raw markup inside,** one fence per message, a short lead-in before it and any commentary after. The user copies from the terminal: a fence keeps the markup intact, while rendered text loses its links and bold, and quote bars are not part of the message.
- **Every ticket, PR or document mentioned is a link** on the words it belongs to, with a short name beside its ID. Never a bare ID or a bare URL.
- **Identifiers, values, paths and line references in backticks.**
- **Plain characters,** as in your replies to the user: no emojis, em-dashes, arrows or imitations of how a tool renders something (a "•" for a bullet).
- **Markdown only where the destination takes it.** There, write clean markdown and let the destination convert it. Where it doesn't (a plain-text email, a form field), write plain text and carry the structure in sentences and line breaks.
- **Asked to shorten or reshape a draft,** rebuild it for the new form; don't just join or trim the lines. The `n-make-concise` command holds the principles for a tightening pass.

## By destination

Read the file for where the text is going, in `~/.claude/skills/n-writing/`:

- **`chat.md`:** a chat message (Slack and the like), or a comment on a ticket or pull request.
- **`tickets.md`:** a ticket or issue, its title included.
- **`documents.md`:** a report, a document in a repository, a pull request description, anything read as a document. Its formatting rules are for markdown documents.
- **`agent-instructions.md`:** instructions for an agent: `CLAUDE.md` and `AGENTS.md` files, skills, commands, agent definitions, briefs.

What a pull request description or a commit message should contain is in the `n-git` skill. A review comment on someone else's change follows the `n-review` command.
