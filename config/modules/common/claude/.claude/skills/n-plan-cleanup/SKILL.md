---
name: n-plan-cleanup
description: Housekeeping for the planning session, whenever it has grown - archive finished workstreams and get the session ready to compact
disable-model-invocation: true
---
Read `~/.claude/skills/n-plan/spec.md` and follow it.

1. **Archive**: move done workstreams from `workstreams.md` to the top of `closed.md`, each as its final entry with the date it closed. Remove entries older than its header keeps.
2. **Commit**.

Then tell me the session is ready to compact, and give me the `/compact` line to run, naming what from the conversation is still worth keeping and isn't in the files: above all the proposals still waiting for my answer, and any draft I haven't used.

$ARGUMENTS
