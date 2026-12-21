---
name: n-ledger
description: Covers an investigation ledger, the working notes of one investigation with what was measured kept apart from what was concluded. Use when the user asks to keep one, when an investigation outgrows the conversation, before adding to or correcting an existing ledger, and when an investigation closes.
argument-hint: "[the investigation]"
---
A ledger separates what was *measured* from what was *concluded*, and makes the dependency between them explicit, so that when a fact turns out wrong it is clear which conclusions die with it. It is the working instrument of one investigation: it holds what is believed now and why, not the story of how that was reached, and it is closed when the investigation ends.

It is yours to keep, like memory organised for one investigation. Start one when the user asks, or when an investigation has grown past what the conversation can hold (it spans days, or its conclusions rest on many findings), and say where it is. Update it without asking, in the same turn a finding or a decision becomes stable: measured, or decided after clear agreement, or reported to the user and not disputed. What isn't stable yet is a conclusion or an open question.

## Sections

**Work state** comes first and has no IDs: where the investigation, and any work that follows from it, stands now. A few lines: what is shipped, in review or waiting on someone, the next step, and the branches, pull requests and files someone resuming it needs. It is rewritten in place whenever that changes, never added to. It is the one place this work's state is kept, and what a later session reads first.

With stable IDs, so entries can be cross-referenced without renumbering:

- **F#: Facts.** What was measured, read or run directly. One claim per entry, stating how it was established (the command, the file and line, the arithmetic, the sample) and when. Long evidence (a run's output, a query result, a transcript) stays in a file beside the ledger; the entry gives the result and points to it. When a fact has one plain consequence, say it in the same entry.
- **I#: Conclusions.** What is inferred, each naming the facts it depends on ("Depends on F4, F7"). An entry earns its place when that dependency is worth tracing: it combines several facts, or facts with outside knowledge, in a way a reader would not rebuild at a glance; or it could be wrong (a hypothesis, an attribution, an estimate someone will rely on). What follows plainly from a single fact belongs in that fact's entry.
- **O#: Open questions.** What is unknown, why it matters, and whether it is the bottleneck now.
- **D#: Decisions and what was said.** One dated line each, with a link where there is one: what was decided and by whom, what was proposed and its status, what was told or sent to someone outside the session and what they answered. These are events, not findings about the subject: they need no dependencies, and a later line supersedes an earlier one.
- **X#: Retractions.** Only for a claim that left the ledger before it proved wrong: reported to the user and possibly relied on, written in a message, ticket, pull request or document, or acted on. Say what was claimed, where it went, what replaces it, and whether that place has been corrected.

## What belongs

- A fact goes in when a conclusion depends on it or when it rules something out. Prefer what is expensive to rediscover and slow to change: how a mechanism works (verified in code), history and intent (git history, tickets), structural gaps.
- Negative results count: a check that ruled something out, or that could not be done (no access, tool failed, out of scope), with its reason. Record the conclusion or the limit, not the attempts.
- Leave out point-in-time snapshots nothing depends on (current counts, queue sizes, the health of a server on a given day). They go stale in days, anyone can re-query them, and they bury what took work to establish.
- Leave out slips that reached nowhere: a failed command, a broken test harness, a query that had to be rerun. If one carries a lesson for later sessions, that is a memory.
- What is pending is not ledger content. Small things set aside along the way go in the work's to-do list (the `n-todo` skill).

## Keeping it

- Facts and conclusions stay strictly separate. A guess, a projection or an extrapolation is a conclusion or an open question, however obvious it seems. A number you computed is a fact; a number you expect is not.
- Record the sample or scope each fact rests on. A first run, or a sample small enough to mislead, waits as an open question until it is repeated on the full scope: widening a sample is the commonest way a fact gets retracted.
- Entries say what holds now. When new evidence changes one, rewrite or remove it and walk the conclusions that depend on it. A refinement, such as an estimate replaced by a measurement, just updates the entry. No strike-throughs, and no "updated on" notes piling up inside an entry. The one exception is a claim that travelled: that gets its X#, never a quiet fix, because that list is what lets a reader calibrate what they were told.
- Tell the user when a correction invalidates something already done or said, in the turn it is found. Routine additions need no report. The user doesn't follow the ledger entry by entry, so say what an entry is about, never only its ID: "this overturns the conclusion that retries are safe: the job reuses the first run's id", not "this invalidates I3 and confirms F7".
- IDs of removed entries are never reused.
- Keep numbers exact, with their date and scope.
- Put the file somewhere durable, in the folder the project's instructions name for session files, not a temporary one. If a ledger for the investigation already exists, use it.

## One investigation, with an end

A different question gets its own ledger, not a new section in this one: a ledger that keeps growing turns into a log nobody can read. When the investigation closes, move what should outlive it to where later sessions will find it (the project's knowledge base if its instructions name one, through the `n-knowledge-base` skill; otherwise memory), and mark the ledger closed, saying where its conclusions went.
