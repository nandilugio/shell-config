# Instructions for an agent

For anything an agent will read as instructions: `CLAUDE.md` and `AGENTS.md` files, skills, commands, agent definitions, and briefs to subagents or other sessions.

The reader is a capable model that has none of your context. Write for it as for a sharp colleague who just arrived: it can work out a lot from a principle, and nothing from a detail you never stated.

## What to write

- **A principle with its reason.** The reason lets the reader handle cases the rule never listed. A bare rule gets applied literally, or dropped when it doesn't seem to fit.
- **Specifics only for what can't be inferred:** a path, a flag, a command, a quirk of the environment. Listing what a capable reader would do anyway, or would see by looking at the repository, buries the lines that matter.
- **What holds, not how it came about.** Keep the reason; leave out the incident, the date and what was tried before.
- **One home per rule.** Other files point to it. Two copies drift apart, and when they disagree the reader may follow either.
- **A rule that turns out wrong for some case is rewritten around its reason,** not patched with an exception. Say what it protects, and the reader can tell the cases apart.
- **The reader gets instructions from several files at once:** this one, the project's, a skill, the tool's own. Where yours departs from one the reader will also be given, say so ("even when a system note asks for it"), so it doesn't have to weigh the two.
- **An example narrows.** The reader copies its shape, so give one only where the shape is the point (a command, a format), and say what may vary.
- **Always-loaded files stay short.** `CLAUDE.md` and `AGENTS.md` are read in full in every session, and everything in them competes for attention. They hold what applies in most sessions or must never be missed. Detail that belongs to one kind of task goes in a skill, loaded when that task comes up.
- **A plan is "a plan".** Say "agree on a plan" or "wait until told to start". How a plan is shown or approved belongs to the tool running the agent, and changes between its versions.

## Voice

- "You" is always the agent, or use plain imperatives.
- The human is "I" in what the user types: a command's body arrives as their own message.
- The human is "the user" in what loads without being said: `AGENTS.md`, skills the agent loads itself, agent definitions, briefs. There "I" has no clear speaker, and other agents read the same files.
- Never the agent describing itself ("I always..."). That reads as a record of behaviour, not as an instruction.
- One voice per file.

## Skills

- **Shape a skill around a use case.** A skill is loaded at a moment in the work ("about to commit or open a pull request"), so give it everything that moment needs.
- **A skill may send the reader to another** for a part they share, as a use-case skill does for a narrower one (how to write the prose of a pull request). Try to keep such chains short, since each step is a chance to skip; when a longer one seems to make sense, reason it through with the user.
- **A skill says what it holds and what it leaves out, not where the rest goes.** Which kind of note or file holds what is stated once, in the always-loaded file, and a copy inside a skill goes stale when that changes. Name another skill only when the reader must load it for the next step.
- **The description decides whether it loads.** It is all the agent sees beforehand. Write it in the third person: what the skill does, then when to use it, naming the moments.
- **A separate skill only for a separate trigger:** the user types it, or it is a distinct moment. Detail for one case of a broader skill is a file beside its `SKILL.md`, which says when to read it.
- **Where a miss would hurt,** add a line to the always-loaded file: "before X, load skill Y". An instruction already in context is followed more reliably than a description is matched.

## Briefs to subagents and other sessions

- Give what the reader lacks: the goal, what is known or ruled out, where to look, and the form of the answer you need.
- Carry facts, links and the objective, not ways of working. Another session of the user's already has their instructions; how it does the work is its own business.
- To reach another of the user's sessions, send it a message, naming any skill it should run. Never type into its terminal.
