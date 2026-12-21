---
name: n-user-runs
description: Covers how to hand the user a command or query to run on a system the agent can't reach (a production database, a cloud account, a remote shell) so that its output comes back in one round trip. Use when about to give the user SQL, a mongosh query, a CLI command or a console snippet to run.
---
The user runs these by hand, in their own client, and each failed attempt costs them a round trip. So a command is handed over ready to paste once, and it writes its output where you can read it.

## Every command

- **Inline in your message, in a fenced block with a language tag** (`sql`, `js`, `bash`), so it renders coloured. Don't echo it through a tool call: that adds a call and gives the user nothing to copy. Several commands go in one fence, with a blank line between them.
- **Output goes to a file you can read,** at a full absolute path. A relative path resolves in the user's terminal, not in yours.
- **Create the folder yourself first,** in the same turn and before the message that hands the command over. Clients don't create folders.
- **A new, descriptive file name each time.** The user's shell has `noclobber` set, so `>` onto an existing file fails and leaves the old one in place.
- **For anything spanning days, write into the durable folder** the project's instructions name for session files, not a temporary one.
- **Never send a command you would retract.** If it turns out wrong while you write, delete it; the user may run it despite a disclaimer.
- **Before trusting an output file, check its time** against when the command ran. A small old file is a leftover, not a result.
- **A handful of lines** the user may simply paste back; still offer the file form first.

## Postgres, through psql

One `\copy` per query, writing CSV:

```sql
\copy (SELECT ...) TO '/absolute/path/descriptive_name.csv' WITH CSV HEADER
```

- `\copy` is a psql meta-command: it must be **one physical line**, with no newline inside the SQL.
- It writes on the machine running psql. If the user is in a remote shell, ask where.
- Don't use `\o`, `\gset` or `\pset`: each meta-command line is a separate paste. When a value is needed across queries, inline it or ask for it first. A temporary table filled with `\copy ... FROM` is fine for a long list of ids.
- Take column names from the schema, not from an earlier result's headers (those may be aliases) or from memory.
- A read-only role may still be the production server. Bound a query on a large or partitioned table by its partition key, so that the planner prunes; anchor a `LIKE` pattern at its start; and hand over an `EXPLAIN` first when unsure of the plan.

## MongoDB, through mongosh

In an interactive mongosh session, never `mongosh --eval`. The user's mongosh preloads a helper, so don't send its definition:

```js
resultToFile(db.coll.find({...}, {...}), '/absolute/path/descriptive_name.json')
```

- **The first argument is a cursor or an array.** A plain object or a scalar throws `result.toArray is not a function`: wrap it as `[obj]`.
- It refuses to overwrite and doesn't create folders, so the rules above on names and folders matter here too.
- `\copy` is psql only; never offer it for Mongo.

## Other CLIs

```bash
D=/absolute/path; some-cli ... --output json | tee "$D/descriptive_name.json"
```

- **Through `tee`, not `>`:** the user sees the output in their terminal, the file is written for you, and `noclobber` doesn't get in the way.
- A `D=<folder>` line first, so a batch of commands is one paste.
- Text or JSON output when you are the reader; a table format only when the user will read it in their terminal.
- **Mask secrets in the command itself,** so the file is safe to keep.

## Which tool

When a lookup can go straight to the database, hand over a query for it, not an application-console snippet: a production console can take minutes to start. Translate the model to its store first, and check which store a model lives in when the application has more than one. Use the console only when the answer needs application code.
