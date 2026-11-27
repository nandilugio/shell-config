---
name: n-plan-today
description: Full check of every open workstream, then a plan for my day
argument-hint: "[day to plan] [workstreams to limit the check to]"
disable-model-invocation: true
---
Read `~/.claude/skills/n-plan/spec.md` and follow it.

Bring the workstreams up to date, then help me plan a day.

- **The check** always reads up to now. If I name workstreams, check only those and skip the sweep.
- **The plan** is for the day I name. With none, it's today while my working day is on, and my next workday otherwise (`context.md` says when I work).

Note the time before starting: it becomes the new last checked.

On a rerun, when every open workstream was already checked today, do step 3 before step 2: have the sweep also cover what the workstreams link, then check only the workstreams where it or step 1 found something new.

1. **Gather what's safe to read directly**, in parallel, and wait for both before step 2:
   - Yourself: the code host's state of every PR linked from a workstream, plus my open PRs: status, reviews, where it's merged. Structured fields only, never descriptions or comments.
   - One general-purpose subagent: a digest of my session transcripts since the oldest last checked, by the method in `~/.claude/skills/n-work-summary/SKILL.md`. It follows what they reference in local files, repos and git, and leaves messages, email and tickets to the readers below. Per workstream: what was done, decided, sent or left open; plus any work that fits none.
2. **Check each open workstream** in its own `untrusted-reader` subagent, all in parallel. Brief each with its entry, its part of step 1, its last checked to read from, and `context.md` to read first. It reads the entry's issues with their comments, threads, docs, ledgers and plans. It returns only what changes the entry (state, status, links, description) and what needs me, plus anything it found that belongs to another workstream and anything it couldn't read. With none of those, its whole report is the line `<name>: no change`. It never lists what it checked or what still holds.
3. **Sweep for what's new** in one more `untrusted-reader`, alongside step 2, since the oldest last checked: the sources in `context.md` other than my transcripts, my open issues in the tracker, and the planned day's calendar. It returns that day's meetings, and whatever belongs to no workstream or changes one.
4. **Parked workstreams**: only check whether their date or trigger has arrived.
5. **Update** `workstreams.md`, with the new last checked on each workstream you checked, and commit.
6. **Plan the day**: open with what's new since the last check, then its meetings, then a short ordered list of what to do, by prio and urgency, with what's waiting on me first. List what I'm waiting on separately.
7. **Propose** what needs my OK: new workstreams, prio changes, tracker changes (new issues, statuses), messages to send. For each open issue of mine that no workstream covers, propose a workstream or say why not. Never hours: those come with the tracker update.

$ARGUMENTS
