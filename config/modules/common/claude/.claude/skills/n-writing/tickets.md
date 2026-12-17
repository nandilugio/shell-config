# Tickets and issues

A ticket describes **the problem**: what is wrong, when it bites, why it matters now, and where any existing marker of it lives (a pending test, a log line, a ticket it blocks). It does not prescribe the fix.

The ticket outlives the approach. Naming the files to touch and the decisions to take fixes a solution before review can challenge it, and the ticket goes stale as soon as the implementation differs. The cause and the plan belong in the pull request, where they are reviewed; the commits carry them afterwards.

- **Write:** the problem, how far it reaches, why now, a pointer to any marker.
- **Cut:** "fix in `<file>`", "do X, not Y", and anything that only makes sense to whoever already investigated.
- **A code name stays** only where it tells the next developer where the problem shows up, not where to work.
- **With no pull request** (an incident fixed in the data, an investigation): the description still states only the symptom. A comment carries the findings, what was done and the follow-ups.

## Titles

Short, easy to spot when scanning a board, in words people already have in mind.

- A title names the problem too.
- The exception is work requested from outside (a customer, another team asking for a feature): there it names the requested change.
- A whole sentence as a title is too long.

## Formatting

Light, as for chat messages (`chat.md`): bold lead-ins and lists, no headers or tables, in markdown where the tracker takes it. Show the title and the description to the user before creating anything.
