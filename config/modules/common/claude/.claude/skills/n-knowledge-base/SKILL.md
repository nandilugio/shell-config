---
name: n-knowledge-base
description: Covers a project's knowledge base, a folder of topic documents on how things work that took real effort to establish. Use when about to investigate or change an area the knowledge base may cover, when a finding is worth keeping beyond the session, when closing an investigation ledger, or when the user asks to record or look something up there.
argument-hint: "[what to record or look up]"
---
A knowledge base holds what took real work to learn about how a project's systems behave, so that a later session starts from it and not from zero. It lives a long time and nobody maintains it on a schedule, so it only works if two things hold: little goes in, and nothing in it is relied on without a cheap check.

It is in the folder the project's instructions name: an `INDEX.md` with a line per topic, and a file per topic. A project whose instructions name none has no knowledge base: keep such findings in memory, and don't create one unasked.

## What goes in

A finding earns a place when all of these hold:

- It took real effort to establish: reading across several files or systems, running queries, studying an external system's documentation.
- No single file shows it. It is how pieces fit together, or a consequence that appears somewhere else.
- A light read gets it wrong.
- It changes slowly.

A procedure that worked on a live system (a data repair, a recovery) counts when it rests on such a finding. Record it with the mechanism that makes it right, and with what would make it wrong.

What the code or its own documentation says plainly stays out. So do the user's preferences, where a piece of work stands and the path an investigation took: none of them says how the system behaves.

Topics are few and broad: a mechanism or an area ("how sessions are authenticated"), never a ticket or a work session. Add to an existing topic before starting a new one, and agree a new topic with the user first. An addition to an existing topic needs no approval; tell the user what it says.

## A topic

It is written for someone about to work in the area, an agent or a person, who reads it before the code. Its shape follows the subject. Whatever the shape:

- **It names what it rests on:** per repository, the commit it was read at, the date and the paths; for an external source (a vendor's documentation, a dashboard), the date it was read. This is what makes the check below cheap.
- **It states what is believed now,** in the present tense. No record of what was once thought: a wrong statement is fixed or deleted, and a topic that no longer earns its place is deleted whole.
- **A reading that looks right and isn't is stated as what is true** ("a retried job reuses the first run's id"), not as the story of the mistake.
- **A measurement carries its date and scope.** It is a snapshot; keep only those that shape the understanding.

## Before relying on a topic

A topic says how things stood at the commit it names. Check it against today before building on it:

- For each repository it rests on, `git log --oneline <commit>..HEAD -- <paths>`. No changes: rely on it.
- Changes: read what changed, correct the topic where it differs, and move the commit and date forward, only for the paths you re-read.
- A check you can't make (the repository isn't here, the source needs access you lack): use the topic as a lead, and say so when you pass its content on.
- A measurement is never current. If the answer depends on one, measure again.

When a statement turns out wrong, fix it in the same turn and tell the user what it said and what holds, calling out anything already done or said on the strength of it.

## With memory and ledgers

One home per finding. When a topic covers something a memory also holds, the memory keeps what changes behaviour and a pointer to the topic, not a second copy. When an investigation ledger closes, its lasting conclusions move into a topic.
