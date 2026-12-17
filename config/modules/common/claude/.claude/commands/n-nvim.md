---
description: Get an nvim for this session, to show me files in
---
Set up an nvim for this session that you can open files in for me to read. I start it myself, wherever I want it. Run:

```bash
sock=~/.cache/nvim/claude/$CLAUDE_CODE_SESSION_ID.sock
if nvim --server "$sock" --remote-expr 1 >/dev/null 2>&1; then
  echo "Already running: $sock"
else
  mkdir -p -m 700 "${sock%/*}" && rm -f "$sock" && echo "nvim --listen $sock"
fi
```

If it printed a command, copy it to the clipboard with this OS's tool (pbcopy, etc.), and also show it to me. If all goes well, keep your reply to "Copied: `...`".

Then, whenever you have a file to show me, open it there if that socket answers, never with keystrokes (`--remote-send`, `tmux send-keys`: in insert mode they become text) and never with plain `--remote` (with no server it opens nvim inside your own shell):

```bash
nvim --server ~/.cache/nvim/claude/$CLAUDE_CODE_SESSION_ID.sock --remote-expr "execute('drop +<line> ' .. fnameescape('<path>'))"
```

`+<line>` is optional; double any `'` in the path. After you change a file that is open there, reload it with `execute('checktime')`, unless `getbufvar('<path>', '&modified')` is 1: then it has my unsaved edits, so tell me instead.

You may use the socket for whatever else the user needs. Judge each call by its result, not by what nvim prints: through the socket it reports errors it would hide at its own prompt (on reloading a markdown buffer, for instance). When the result is right, don't mention them, not even to say they were harmless. When a result matters, check it (the buffer, its lines, `&modified`). Mention all relevant interactions in a few words, and raise anything else only if there are problems or somehow it needs my attention.

To show me changes, put committed ones in my review mode and uncommitted ones never: it is built around commits.

**Uncommitted changes:** leave review mode off and open the changed files with gitsigns on its default base, the index, which is HEAD while nothing is staged (`require("gitsigns").reset_base(true)` if something changed it). Tell me `<leader>ugd` turns on the inline diff and `]c` moves between hunks. Review mode on a branch with no commits of its own reviews the branch's last commit instead, uncommitted changes included, so its file list shows that commit's files: misleading.

**Committed changes, in review mode** (my nvim config, `~/.config/nvim`: `lua/setup/review.lua`, help in `:help review-mode`):
- Enter: `execute('cd ' .. fnameescape('<repo>'))`, open a changed file with `drop`, wait about 3 s, then `execute('Review')`: a review of the branch against its merge-base with develop, master or main. Doing it back to back once left the buffer comparing against HEAD (0 hunks) although the review's base was the merge-base; `require("gitsigns").change_base('<base>', true)` fixed it. Check the buffer's base with `require("gitsigns.cache").cache[vim.api.nvim_get_current_buf()].git_obj.revision` and its counts with `vim.b.gitsigns_status_dict`.
- Move to a commit: `luaeval('(function() vim.schedule(function() local d, w = require("setup.review").go_to("<sha>"); if d then vim.notify(d) elseif w then vim.notify(w, vim.log.levels.WARN) end end) return "scheduled" end)()')`, scheduled so the call returns. The review's first checkout asks with `vim.fn.confirm` ("Now: `git switch --detach …`. Run?") and only I can answer it (no keystrokes, and the flag is module-local), so tell me to. Later moves don't ask.
- Leave it yourself once I'm done reviewing (I say so, or we move on to pushing or other work), without asking: `require("setup.review").toggle()`, scheduled the same way, then check `require("setup.review").active()`. Leaving switches git back to where the review started, unless HEAD was moved by hand meanwhile (then it stays); a switch it has to make is refused while there are uncommitted changes. Check git before and after.
- Keys to tell me: `]v` and `[v` walk the commits, `<leader>gi` shows a commit's message and patch, `<leader>gD` lists the changed files, `<leader>gQ` sends the hunks to quickfix, `]c` moves between hunks in the file, `<C-o>` goes back after `gd`.

**Two files side by side:** my nvim splits to the right, so `execute('tabnew A | vert diffsplit B')` puts A on the left and B on the right. Open the "before" file first. Before telling me which side is which, check it (`winnr()` and `bufname()` per window).
