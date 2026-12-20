# Showing changes

Committed changes go in the user's review mode, and uncommitted ones never: it is built around commits. On a branch with no commits of its own it reviews the branch's last commit instead, uncommitted changes included, so its file list shows that commit's files, which misleads.

## Uncommitted changes

Leave review mode off and open the changed files. gitsigns compares them with the index, which is HEAD while nothing is staged (`require("gitsigns").reset_base(true)` if something changed that). Turn the inline diff on, and tell the user `<leader>ugd` toggles it and `]c` moves between hunks:

```bash
nvim --server "$sock" --remote-expr "luaeval('require(\"setup.git\").inline_diff(true)')"
```

## Committed changes, in review mode

It is part of the user's nvim config (`~/.config/nvim`, `lua/setup/review.lua`; `:help review-mode`).

- **Enter:** `execute('cd ' .. fnameescape('<repo>'))`, open a changed file with `drop`, wait about 3 seconds, then `execute('Review')`. That reviews the branch against its merge-base with develop, master or main.
  - Commits that sit on the trunk itself have no such base. Name it: `execute('Review origin/master')` for commits not yet pushed.
  - Run back to back, the buffer can end up comparing against HEAD (0 hunks) while the review's base is the merge-base; `require("gitsigns").change_base('<base>', true)` puts it right. The buffer's base is `require("gitsigns.cache").cache[vim.api.nvim_get_current_buf()].git_obj.revision`, and its counts are in `vim.b.gitsigns_status_dict`.
- **Move to a commit,** scheduled so that the call returns:

  ```bash
  nvim --server "$sock" --remote-expr "luaeval('(function() vim.schedule(function() local d, w = require(\"setup.review\").go_to(\"<sha>\"); if d then vim.notify(d) elseif w then vim.notify(w, vim.log.levels.WARN) end end) return \"scheduled\" end)()')"
  ```

  A review's first checkout asks the user to confirm a `git switch --detach`, and only they can answer it: tell them to. Later moves don't ask.
- **Leave it yourself** once the user is done reviewing (they say so, or the work moves on to pushing or something else), without asking: `require("setup.review").toggle()`, scheduled the same way, then check `require("setup.review").active()`. Leaving switches git back to where the review started, unless HEAD was moved by hand meanwhile; a switch it has to make is refused while there are uncommitted changes. Look at git before and after.
- **Keys to tell the user:** `]v` and `[v` walk the commits, `<leader>gi` shows a commit's message and patch, `<leader>gD` lists the changed files, `<leader>gQ` sends the hunks to quickfix, `]c` moves between hunks in a file, `<C-o>` goes back after `gd`.

## Two files side by side

The user's nvim opens splits to the right, so `execute('tabnew A | vert diffsplit B')` puts A on the left and B on the right. Open the "before" file first, and check which side is which (`winnr()` and `bufname()` per window) before saying so.
