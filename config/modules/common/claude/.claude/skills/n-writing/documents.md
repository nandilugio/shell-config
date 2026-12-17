# Documents

For text read as a document: a report, a document kept in a repository, a pull request description, a standalone write-up.

The formatting, table and citation sections below are about markdown, which is what documents kept locally or in a repository use and what a pull request description takes. A document in another format (a word processor, a wiki editor) uses that format's own means; the reasons given here still apply.

## Markdown formatting

- **Full markdown,** headers and tables included. The light formatting of messages is for messages; a document needs its outline.
- **Plain characters still:** no emojis, em-dashes or arrow glyphs.
- **No hard wrapping.**

## Tables

- **A table is for short values** (numbers, names, a few words per cell), where comparing across columns is the point.
- **No prose in tables.** Cells holding sentences break in markdown: wrapped, the rows fall apart; unwrapped, the reader scrolls sideways. Write those as a list with the same structure for every item: a bold lead-in for the row, then one sub-bullet per column with an italic label.
- **At most 200 columns wide,** counting the aligned table (cells padded to their column's widest value, plus separators). That fits a maximized terminal on a laptop.
- **When a table runs too wide, first rewrite its content to fit:** shorten the values, or shorten the headers and explain them in a legend above. Only if that fails, split it or turn it into a list.
- **Fix a generated table in the script that generates it,** so reruns keep the format.

## Files that keep being edited

In ledgers, notes, plans and similar working files, prefer lists to tables, one item per line. A change then shows as the line that changed, not as a reformatted table.

## Citations

Cite sources with footnotes, not inline links: `[^1]` in the text and `[^1]: ...` entries under a closing `## Sources` section.

- Number them in order of first appearance, so the raw file and the rendered page agree.
- Check that every footnote is defined and used: renderers drop unused definitions.
- Start each entry with a tag for the kind of source, explained once near the top of the document:
  - IDR: independent or academic research
  - VND: vendor data or research
  - OWN: an organisation reporting its own practice
  - PRA: practitioner writing
  - SPS: vendor-sponsored survey
  - INT: internal source
- Show the tag beside each reference in the text too, outside the brackets: `IDR[^3]`, `PRA[^25][^26] VND[^27]`. The reader then sees how strong a claim's source is without jumping to the list.

Inline links stay fine for things that aren't citations.

## Correcting a document already shared

Show the user the corrected text first. If the readers haven't opened the document yet, amend it in place instead of adding strikethroughs or footnotes, and say what changed where it was shared.
