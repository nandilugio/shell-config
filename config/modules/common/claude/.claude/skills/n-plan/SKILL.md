---
name: n-plan
description: Answer a question about my workstreams from the n-plan planning repo; defaults to where the open ones stand
argument-hint: "[question about my workstreams]"
disable-model-invocation: true
---
Read `~/.claude/skills/n-plan/spec.md` and follow it.

Answer from the planning repo. Beyond the transcripts, read the sources only where the question needs something fresher than the workstream entries. With no question, summarize where my open workstreams stand, by prio.

Question: $ARGUMENTS
