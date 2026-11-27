---
name: n-plan-tracker
description: Bring the issue tracker up to date from my edited work summary - issues, statuses and hours - and index the period for the planning meeting
argument-hint: "<my edited work summary>"
disable-model-invocation: true
---
Read `~/.claude/skills/n-plan/spec.md` and follow it. Then read the issue tracker section of `context.md`: which tracker it is, its facts, and where hours go all come from there.

Let's bring the tracker up to date with the work I did, usually over a week: **get input, get state, map, plan, approve, persist, validate, index**. Nothing is written to the tracker before I approve the plan. When you mention an issue, say whose it is if it isn't mine.

**Get input.** My summary has one block per day and one line per strand of work, like `5h: imports: dead worker, PROJ-457 PR #481`. The hours and the short comment are what I want logged. I build it from `/n-work-summary` and then edit it: I add work the transcripts don't show and remove what isn't for the company. If I haven't given one, run `/n-work-summary` for my current tracker week (`context.md` says how it runs) unless I name another period, and wait for my edited version.

**Get state.** Read-only, before any mapping:
- What `context.md` lists as the state to gather.
- My own activity in the tracker during the period (hours logged, issues created or changed), so nothing is done twice.
- The team's period, in an `untrusted-reader` subagent: what teammates logged and created, returning only what differs from `context.md` or touches my work: new epics or issue types, conventions that changed, meetings logged differently, their issues my work touched.
- The period's meeting notes, in an `untrusted-reader` subagent: what I reported that matches no summary line or issue. A weak signal: it becomes a question in the plan, never a change.

**Map.** Match each summary line to an issue, by key, PR, branch or a search on the subject, following the rules in `context.md` for where hours go. Don't guess: when the mapping isn't obvious, ask me. When one line covers several issues, propose a split that adds up to that line's hours; if I ask for the split to follow the real time spent, measure it from the transcripts the way `/n-work-summary` does.

**Plan.** One message with everything that would change, so I approve it in one go. Short lists per category, no tables:
- New issues: type, epic, title, description and target status.
- Changes to existing issues: assignee, sprint, status, parent, links.
- The audit: every issue of mine in the current sprint checked against its real state (git, PRs, my input), with the status changes it calls for, plus anything still open from the previous sprint that isn't in the current one.
- The hours, grouped by day, each day's total next to my summary's.
- What the team's period and the meeting notes turned up, and any open questions.

**Approve.** Wait for my explicit go-ahead. Every round of feedback means proposing a new plan; the only way forward is a plan approved as a whole. Then apply exactly that plan, nothing more.

**Persist.** In this order: create issues, update existing ones (fields, then status changes), add links, then hours. If a write fails, don't work around it: carry on with the rest, skip what depends on the failed one, and at the end report what failed and what was skipped, so we troubleshoot together.

**Validate.** Re-query everything touched and report briefly: per issue its status, sprint, assignee and hours logged in the period, and per day the logged total against my summary. Say plainly if anything doesn't match.

**Index.** Close with an index of the period I can scan when I present it in the planning meeting: the issues I worked on, most hours first, one block per issue, a blank line between blocks, no list bullets. Each block has three lines, the first two ending in two spaces so they render as separate lines:
1. hours, key, title, then in brackets the workstream name and the owner if it isn't me;
2. the issue's status, with a few words of why when it helps, or a short phrase where no single status applies;
3. a one-line summary of what the time went to, written to be said out loud.

Meetings and reviews go last, after a `----` line, also most hours first.

Like:
```
20h: **PROJ-498** "Guaranteed daily refresh time for customer reports" [report refresh]  
Doing  
queue capacity analysis, design doc, options, comms with the team lead and support

5h: **PROJ-667** "Discovery mostly returns empty user data..." [follower nulls; Ana's]  
Peer review, waiting on Ana's PR  
follower-nulls investigation, PR #488

----

3h: **PROJ-701** "Code reviews" [reviews]  
Recurrent  
reviews of PR #52 and PR #490
```

**Writing.** Plain ASCII, no emojis or em-dashes. Show me every title, description and comment before writing it, and post a comment only after I approve its text.
- Titles state the outcome or the problem, in plain words.
- Descriptions: one line of context, then a few one-line bullets if needed. Leave out values, config and history; keep code names only where they tell the next dev where to work. Investigations can use short sections (Request, Background, Findings, Scope). Start tighter than feels right.
- Recurring issues get a generic one-line description; the period's specifics live in the worklog comments.
- Worklog comments are my words from the summary, minus the workstream's name when the issue already says it. Keep a topic prefix that tells apart work within one issue, like "follower nulls:" on a broader discovery issue. Otherwise don't reword.

When we learn something new about the tracker or its conventions, propose adding it to `context.md`.

Input: $ARGUMENTS
