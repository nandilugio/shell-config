---
name: n-plan-check
description: Check the n-plan setup is complete and consistent, and offer fixes
disable-model-invocation: true
---
Read `~/.claude/skills/n-plan/spec.md` and follow it.

Check each item and report it as fine or not, with the fix:
- A CLAUDE.md in context names the planning repo, that path is a git repo, and its own CLAUDE.md grants the commit exception.
- The repo has `CLAUDE.md`, `workstreams.md`, `context.md` and `closed.md`.
- `context.md` holds everything the spec says it does, and nothing in it contradicts the skills or looks stale.
- Workstream entries follow the format in the spec.
- My user-level instructions have the risky data access protocol and the rule that references are links with a short name.
- This workplace defines an `untrusted-reader` agent, and its tools are read-only and cover every source in `context.md`.
- The skills `n-plan`, `n-plan-today`, `n-plan-pick`, `n-plan-update`, `n-plan-standup`, `n-plan-tracker`, `n-plan-cleanup` and `n-plan-summarize` are installed, and so is `~/bin/n.tmux-claude-session-open`, which `n-plan-pick` runs.

Say what each fix would be. Apply only those inside the planning repo.

$ARGUMENTS
