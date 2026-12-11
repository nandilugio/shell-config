---
name: n-plan-today
description: Full check of every open workstream, then a plan for my day
argument-hint: "[day to plan] [workstreams to limit the check to]"
disable-model-invocation: true
---
Read `~/.claude/skills/n-plan/spec.md` and follow it.

Bring the workstreams up to date, then help me plan a day.

- **The check** always reads up to now. If I name workstreams, check only their links and skip what else is new.
- **The plan** is for the day I name. With none, it's today while my working day is on, and my next workday otherwise (`context.md` says when I work).

Note the time before starting: it becomes the new last checked.

1. **Gather what's safe to read directly**, in parallel, and wait for both before step 2:
   - Yourself: the code host's state of every PR linked from a workstream, plus my open PRs: status, reviews, where it's merged. Structured fields only, never descriptions or comments. Also the current name of every session the entries list, since I rename them.
   - One general-purpose subagent: a digest of my session transcripts since the oldest last checked, by the method in `~/.claude/skills/n-plan-summarize/SKILL.md`. It follows what they reference in local files, repos and git, and leaves messages, email and tickets to the readers below. Per workstream: what was done, decided, sent or left open; plus any work that fits none.
2. **Read each source** in its own `untrusted-reader` subagent, all in parallel: one per source in `context.md` that step 1 didn't read, with sources of the same provider together. Brief each with `workstreams.md` and `context.md` to read first and with step 1's output, and ask it to make its reads in as few rounds as it can. In its source, for all the workstreams at once, it reads:
   - every link the entries have there, from that entry's last checked;
   - whatever else is new there since the oldest last checked, searched by date and not only by the workstreams' terms.

   A source with an `Unread` line in the file is read from that line's time instead. It may open a reference into another source to understand an item, never sweep that source. It returns one line per link, `<workstream> | <link> | no change` or what's new on it; then, per workstream, what changes the entry (state, status, links, description) and what needs me; then what belongs to no workstream, and what it couldn't read. Every item comes with the link to the item itself, its author and its date. The tracker's reader also returns my open issues and which of them no entry links; the calendar's, the planned day's meetings.
3. **Parked workstreams**: only check whether their date or trigger has arrived. For those where it has, propose resurfacing, parking again with a new date, or closing.
4. **Update**: first check each report has a line for every link in its source, and ask its reader for any that's missing. Then update `workstreams.md`, with the new last checked on each workstream you checked, and commit.
5. **Plan the day**: open with what's new since the last check, then its meetings, then a short ordered list of what to do, by prio and urgency, with what's waiting on me first. Give each item the session to do it in: the one from its entry that fits the work, or a new one and what to start it from. List what I'm waiting on separately. Close with whatever a report named that reached neither an entry nor the plan, and why.
6. **Propose** what needs my OK: workstreams for work I haven't started, prio changes, tracker changes (new issues, statuses), messages to send. For each open issue of mine that no workstream covers, propose a workstream or say why not. Never hours: those come with the tracker update.

$ARGUMENTS
