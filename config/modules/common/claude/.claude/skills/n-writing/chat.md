# Chat messages and comments

For chat (Slack and the like) and for comments on tickets and pull requests: text read as a message, not as a document.

## Formatting

- **A message stays light.** A bold lead-in for a paragraph's topic, a numbered list for ordered actions, a plain list for the rest. Nothing that turns it into a document outline: no headers, tables, quote blocks or rules.
- **No hard wrapping.** Lines flow; the destination wraps them.

Most chat tools and trackers take markdown, typed or converted on paste. Where the destination does:

- **Use only** bold, italics, `-` and numbered lists, inline code and fenced blocks. The heavier elements also render unevenly across tools.
- **Backticks** on identifiers, method names, status codes, environment variables, endpoints, error strings, and file paths with their line (`payment.rb:198`).

Where it doesn't, write plain text with the same restraint: short paragraphs, simple lists, no markup characters.

## Slack, for drafts the user pastes

Slack converts standard markdown when text is pasted into its composer, so write drafts in standard markdown:

- **Bold is `**text**`, italics `*text*`.** A single asterisk pasted comes out as italics.
- **Links are `[text](url)`,** on the words they belong to. They do render when pasted; `<url|text>` does not. Don't add a caveat saying links may not work.
- **`-` bullets** become real bullets.
- **Mentions are `@Full Name`** as Slack displays it. `<@U...>` codes don't work in pasted text.
- **Text copied back out of Slack loses its formatting.** When the user pastes an edited draft back, put the markup in again.

A message sent through Slack's API or a connector, instead of pasted, takes Slack's own syntax: `*bold*`, `_italics_`.
