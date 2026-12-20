# Reviewing a plan in nvim

For a plan, or any text of yours the user will go through and comment on. They comment inside the file, you answer in the conversation and change the file, and the inline diff shows them what changed, so nobody rereads the whole text each round.

## Setting up

- **The file lives in a `plans/` folder** of the session's durable folder (the one the project's instructions name for session files). That folder is its own local git repository, never pushed, holding only plans.
- **Commit the plan as the baseline** before showing it, so that the diff starts empty. Where git has no identity configured, pass one on the command line (`git -c user.name=... -c user.email=... commit`), not through its config.
- **Open it** as any file, then turn the inline diff on. It shows everything since the last commit, the user's own lines included:

  ```bash
  nvim --server "$sock" --remote-expr "luaeval('require(\"setup.git\").inline_diff(true)')"
  ```

- **Tell them how it goes:** comments on a line of their own starting with `>>`, under the text they are about; small edits made directly; then "check". `]c` moves between changes.

## A round, on "check"

1. **The plan file is yours to keep.** If its buffer has unsaved edits, save it and go on:

   ```bash
   nvim --server "$sock" --remote-expr "luaeval('(function() vim.api.nvim_buf_call(vim.fn.bufnr(_A), function() vim.cmd(\"silent write\") end) return 1 end)()', '<path>')"
   ```

2. **Read only what is new:** a diff against your own copy of the file as you last left it, kept outside that repository. `>>` lines are comments to answer. Anything else is the user's edit, and stays unless it breaks something.
3. **Answer in the conversation,** briefly, each comment that needs it. Apply what follows from them, remove the `>>` lines, reload the buffer with `execute('checktime')`, and refresh your copy.

A question asked with the cursor on a line, or with lines selected, needs no comment in the file: read the line or the selection.

## "Clear the diff"

When the diff gets noisy, or the plan is agreed, commit it, wait about two seconds, then `execute('Gitsigns refresh')`. Run right after the commit, the refresh keeps the old marks.
