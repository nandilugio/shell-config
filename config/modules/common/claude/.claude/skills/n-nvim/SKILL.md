---
name: n-nvim
description: Covers the Neovim the user shares with this session - getting one, showing files, changes and plans in it, and what may be done to their editor. Use when about to show the user a file, a diff, commits or a plan to review, when they ask to open, restart or close nvim, and when they ask about what they are looking at there.
argument-hint: "[where to open it: a direction, or copy]"
---
The user reads in their own Neovim, and this session can drive it over a socket: open a file where they will look, put a change in front of them, read what their cursor is on. It is their editor, with their work open in it, so nothing done to it should surprise them.

## The session's nvim

One per session, listening on its own socket:

```bash
sock=~/.cache/nvim/claude/$CLAUDE_CODE_SESSION_ID.sock
nvim --server "$sock" --remote-expr 1 >/dev/null 2>&1 && echo running
```

When none is running, starting one is the user's call:

- **They asked for one** (they invoked this skill, or said so): start it in a split of your own tmux pane, on the side they named in whatever words (`right`, `E`, `below`), or to the right when they named none.

  ```bash
  mkdir -p -m 700 "${sock%/*}" && rm -f "$sock"
  tmux split-window -h -t "$TMUX_PANE" -c "<folder>" "nvim --listen $sock"   # -h right, -v below; add -b for left or above
  ```

  It takes a moment to listen: wait until the socket answers before the first call.

- **They asked for `copy`, or you are not inside tmux** (`$TMUX` is empty): after the same `mkdir` and `rm`, put `nvim --listen $sock` on the clipboard (`pbcopy` on macOS) and show it. They start it wherever they want.
- **They didn't ask,** and you have something to show: say what you would show, and wait.

**That split is the only thing to do to the user's tmux,** where all their work runs. Don't risk killing it: never close/kill anything there, give every command a checked target (an empty one means your own pane!), and if you need to try things out, use a server of your own (`tmux -L <name>`) and kill that one afterwards. To close the split, closing nvim is enough.

Its folder is the one the user is working in, usually a project and sometimes a scratchpad or a notes folder, not your own working directory. Set it when you start nvim (`-c` above, `:cd` later) and change it only when it makes sense, so that opening files is easy for them and the paths their pickers list aren't needlessly long. Opening one file from somewhere else doesn't necessarily change it. When you can't tell where they are working, ask.

How the user invoked this, if they did: $ARGUMENTS

## Showing a file

```bash
nvim --server "$sock" --remote-expr "execute('drop +<line> ' .. fnameescape('<path>'))"
```

`+<line>` is optional; double any `'` in the path. Never plain `--remote`: with no server it opens nvim inside your own shell.

After you change a file that is open there, `execute('checktime')` reloads it, unless `getbufvar('<path>', '&modified')` is 1: then the buffer has the user's unsaved edits, so tell them instead.

## Their editor

- **Reading is free:** buffers, the cursor, the mode, a selection. When they ask about "this line" or what they selected, read it; they shouldn't have to paste.
- **Before changing what they see** (another buffer, the cursor, a reload, the folder), look at `mode(1)` and at `getbufinfo({'bufmodified': 1})`. Someone typing, or in the middle of a prompt, is asked first.
- **No keystrokes** (`--remote-send`, `tmux send-keys`) unless the user agreed to them for the case at hand: in insert mode they become text.
- **A prompt in nvim blocks your call until the user answers it,** and they may not be looking. Quitting with unsaved buffers asks, as does reloading a file whose buffer was edited meanwhile, and review mode's first checkout. Tell them before causing one.
- **Closing or restarting it is agreed first,** and unsaved edits are never discarded (`qall!`) without their word. `execute('qall')` closes it, and its pane with it. nvim keeps the config it started with, so a change to its config shows only after a restart.
- **Judge each call by its result, not by what nvim prints:** through the socket it reports errors it would hide at its own prompt. When the result is right, don't mention them. When a result matters, check it (the buffer, its lines, `&modified`).
- **Say what you did there in a few words,** and raise anything else only when it needs their attention.

The socket, tmux and the clipboard are refused inside a command sandbox: run those commands outside it.

## Changes and plans

Read the file for the case, in `~/.claude/skills/n-nvim/`:

- **`changes.md`:** before showing committed or uncommitted changes, or two files side by side.
- **`plan-review.md`:** before putting a plan in front of them to review, or any text of yours they will comment on.
