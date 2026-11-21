---
name: n-plan-close
description: Weekly housekeeping - review parked workstreams, archive finished ones - and get the session ready to compact
disable-model-invocation: true
---
Read `~/.claude/skills/n-plan/spec.md` and follow it.

1. **Parked**: review every parked workstream and propose, for each, resurfacing, keeping or closing it, with why. Wait for my answers and apply them.
2. **Archive**: move done workstreams from `workstreams.md` to the top of `closed.md`, each with its final state and the date it closed. Remove entries older than its header keeps.
3. **Commit**.

Then tell me the session is ready to compact, and give me the `/compact` line to run, naming what from the conversation is still worth keeping and isn't in the files: above all the proposals still waiting for my answer, and any draft I haven't used.

$ARGUMENTS
