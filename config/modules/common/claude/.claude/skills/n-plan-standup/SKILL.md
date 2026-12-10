---
name: n-plan-standup
description: A short index of what I did since the last standup, to speak from in the meeting
disable-model-invocation: true
---
Read `~/.claude/skills/n-plan/spec.md` and follow it.

Take the range from the standup cadence in `context.md`, up to now. Build the picture from the workstream entries and from a subagent that follows `~/.claude/skills/n-plan-summarize/SKILL.md` for that range, without its calendar part, and returns its summary, so the transcript scan stays out of this session.

Show it in the conversation only, as an index to glance at while I speak:
- **Done**
- **Doing**
- **Blocked or asks**

One line per item, workstream name first, no hours. Name the customer or brand when known. Shorter than feels right.

$ARGUMENTS
