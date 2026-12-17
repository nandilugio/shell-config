---
name: n-plan-pick
description: Open the work session for an item of my plan and give it a starting note. Use when I pick an item to work on, or ask to open or switch to its session.
argument-hint: "[the item or workstream I'm picking]"
---
Read `~/.claude/skills/n-plan/spec.md` if it isn't in your context.

I'm picking up: $ARGUMENTS

1. Find the item's workstream entry and, in its sessions, the Main that fits this work.
2. Open it with `~/bin/n.tmux-claude-session-open <session id>`. It takes my terminal to the session if it's running, and otherwise resumes it in a tmux session of the same name.
   - When the entry has no session for this work, start one with `--new "<name>" <folder>`, named as the spec says, and add its line to the entry. `~/bin/n.tmux-claude-sessions-list` shows its id.
3. Send the session a starting note, as a message and never typed into it:
   - what I'm about to do there;
   - its entry in `workstreams.md` to read, for the links, the state and what changed;
   - if its transcript shows no activity today, to run `/n-hi-again` first.

The note carries facts and the objective. How to do the work is that session's business.
