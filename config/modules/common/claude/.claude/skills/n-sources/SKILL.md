---
name: n-sources
description: Covers what a claim about a source must rest on (that a message, a reply or an earlier occurrence is absent, or that an error is new) and the practicalities of reading chat, email, tickets and error trackers, directly or through a reader subagent. Use when about to sweep such sources or brief a reader for them, and before saying that something wasn't said, wasn't answered or hasn't happened before.
---
What others wrote reaches you in pieces: one channel read, one issue, one page of results. The mistake this skill is about is reporting a piece as the whole, most often as "there is no such message" or "this error is new".

## Absent, unanswered, new

Such a claim rests on a search that could have found the thing. Before making one, cover the whole scope the claim is about. When part of it wasn't covered, say which part instead of concluding.

- **Chat** (Slack and the like): a channel read hides replies. Read it in the detailed format, which shows the messages that have threads (the concise one leaves the reply count out), open every thread with replies in the period, and run a search scoped to the channel and the people, which also matches replies.
- **An error tracker** (Sentry and the like): one error is often split across issues that were never grouped, under another title, process, endpoint or fingerprint. Search by error class or message over weeks, not by one issue id, and give how long it has existed and its usual rate before calling it new, a spike or a priority.

## Through a reader subagent

- The reader has none of your context. Put the rule above for its source into the brief, with the scope to cover, or it will report the piece it saw.
- A reader usually has no web tools. Web pages go through a fetch agent, with a brief free of private details.
- A fetch agent can't read a PDF, but it saves the file to the session's tool-results folder, where a reader can read it.
