---
name: n-plan-update
description: Record in my planning repo what this work session just did or learned about its workstream. Use only when I ask to record or update my workstream there.
argument-hint: "[what to record, if it isn't obvious]"
---
Read `~/.claude/skills/n-plan/spec.md` for the entry format and how a state is written.

First check what this session tracks, since it may have changed while we worked: its branch and PRs, its tickets, and the threads where something was sent or is awaited, including whether what was drafted here was sent.

Then update this session's workstream in `workstreams.md` with what happened here that the entry doesn't show: what was sent, decided or promised, the dates, what it now waits on, and links to add.

- Re-read the entry right before editing, change only that entry, and commit at once.
- Rewrite the state; don't append to it.
- Leave prio, parking and last checked alone. Last checked means every link was read, and this isn't that.
- If the work fits no entry, or touches another one, say so instead of editing: those are the planning session's.

Close with a note for picking this up next time, not an account of the update: what's pending, in order, what each item waits on and from whom, and anything drafted and not sent.

$ARGUMENTS
