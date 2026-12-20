# TODO

Open items, by module. Numbers are per section and never reused, so commit
messages can cite them ("nvim TODO 29"). Closed items are removed; their notes
are in git history: until 2026-11-16 in each module's own `TODO.md`.

## nvim

Paths are relative to `config/modules/common/nvim/.config/nvim/`. Of items
1-41, all but these twelve are closed: the next is 42.

### 14. UPSTREAM BUG — reblame crashes across a rename

**Where:** gitsigns, not this config. `lua/gitsigns/git/blame.lua:230`.

**Symptom:** `r` or `R` in the `:Gitsigns blame` window, on a commit older than
a rename of the file, throws:

```
...gitsigns/git/blame.lua:230: contents must be provided for files without a
base object
```

Hitting Enter leaves you in the old revision with the blame panel gone.

**Cause:** gitsigns asks for the file at its **current** path in the target
revision. Across a rename that path does not exist, so `object_missing` is
true and the `assert(contents, ...)` guard fires. There is **no rename
handling anywhere** in `git/blame.lua`, `actions/blame.lua` or
`actions/diffthis.lua` — no `--follow`, no `-M` (grepped, zero hits, plugin at
f2421c5 2026-08-31).

Hit here because `cheatsheet.md` moved from `dot_config/nvim/` to
`config/home/dot_config/nvim/` in `682d197`, so every reblame crossing that
commit breaks. Confirmed with plain git:

```
$ git cat-file -e d4d6c3af:config/home/dot_config/nvim/cheatsheet.md
fatal: path '...' exists on disk, but not in 'd4d6c3af'
```

Note it is not commit-specific: a reblame "works" only when the line's blame
entry happens not to cross the rename. Two commits that both look broken at the
git level can behave differently depending on which line the cursor was on.

**Minimal repro (verified 2026-09-19):**

```sh
git init repro && cd repro
printf 'one\ntwo\n' > a.txt && git add a.txt && git commit -m 'add a.txt'
git mv a.txt b.txt && git commit -m 'rename a.txt to b.txt'
nvim b.txt      # :Gitsigns blame, cursor on a line from the first commit, press r
```

`git log --follow -- b.txt` traverses the rename without trouble, so the
information is available; gitsigns simply does not ask for it.

**Workarounds:** `<C-o>` back to the working tree. `<leader>gl` (`git log -L`)
follows renames, so it answers the same question without crashing.

**Do:** File upstream at lewis6991/gitsigns.nvim. Then leave it — patching
around plugin internals from this config would be fragile and is against the
few-moving-parts rule.

#### Report, ready to paste

> **Title:** `blame`: reblame (`r`/`R`) asserts when the file was renamed in an
> older commit
>
> Pressing `r` (reblame at commit) or `R` (reblame at parent) in the
> `:Gitsigns blame` window throws when the target revision predates a rename of
> the file:
>
> ```
> ...gitsigns/git/blame.lua:230: contents must be provided for files without a base object
> stack traceback:
>   ...gitsigns/git/blame.lua:230: in function 'run_blame'
>   ...gitsigns/cache.lua:167: in function 'run_blame'
>   ...gitsigns/cache.lua:248: in function 'get_blame'
>   ...gitsigns/actions/blame.lua:489: in function 'blame'
>   ...gitsigns/actions/blame.lua:304
> ```
>
> After dismissing the error the window is left showing the old revision with
> the blame panel closed.
>
> **Repro** (gitsigns f2421c5, Neovim 0.12.5):
>
> ```sh
> git init repro && cd repro
> printf 'one\ntwo\n' > a.txt && git add a.txt && git commit -m 'add a.txt'
> git mv a.txt b.txt && git commit -m 'rename a.txt to b.txt'
> nvim b.txt
> ```
>
> `:Gitsigns blame`, put the cursor on a line attributed to the first commit,
> press `r`.
>
> **Cause:** `reblame()` resolves the revision and then requests the file at its
> *current* path. Across a rename that path does not exist in the target
> revision, so `object_missing` is set and the `assert(contents, ...)` at
> `git/blame.lua:230` fires. `git log --follow` traverses the rename fine, so
> the information is available.
>
> **Expected:** follow the rename (as `git log --follow` / `git blame -C` do),
> or fail gracefully with a message rather than an assertion.

---

### 16. UPSTREAM BUG — blame panel throws once its file buffer is wiped

**Where:** gitsigns, not this config. `lua/gitsigns/actions/blame.lua:389`.

**Symptom:** every cursor move in the `:Gitsigns blame` panel throws, until the
panel is closed:

```
Error in CursorMoved Autocommands for "<buffer=127>":
...gitsigns/actions/blame.lua:36: Invalid buffer id: 126
stack traceback:
  [C]: in function 'nvim_buf_set_extmark'
  ...blame.lua:36:  in function 'hl_line'
  ...blame.lua:389: in function 'on_cursor_moved'
  ...blame.lua:644
```

**Cause:** `r`/`R` put a revision buffer in the file window, and revision
buffers are created with `bufhidden = 'wipe'` (`actions/diffthis.lua:69`). Show
anything else in that window — `<leader><leader>`, `]b`, `:bnext`, closing it —
and Neovim wipes the buffer, because nothing displays it any more.

The panel's `CursorMoved` autocmd still holds the `bufnr` captured when blame
opened (`blame.lua:643-645`). `on_cursor_moved` then calls
`hl_line(bufnr, ...)` at `:391` with no validity check, and
`nvim_buf_set_extmark` rejects the dead id.

Verified directly: a buffer with `bufhidden = 'wipe'` goes invalid the moment
its window shows another buffer, and `nvim_buf_set_extmark` on it returns
`Invalid buffer id`.

**This is an oversight rather than a design problem.** The `CursorMoved` /
`BufLeave` autocmd registered immediately above, at `blame.lua:628-637`, already
guards the same variable:

```lua
if api.nvim_buf_is_valid(bufnr) then
  api.nvim_buf_clear_namespace(bufnr, ns_hl, 0, -1)
end
```

as does the `WinClosed` handler at `:662`. Only the `CursorMoved` at `:643`
omits it. A one-line guard in `on_cursor_moved`, or a `BufWipeout` autocmd
closing the panel with its buffer, would fix it.

**Repro:**

```sh
nvim <file>          # any file in a git repo with history
:Gitsigns blame      # then r on any older commit
<C-l>                # focus the file window
:bnext               # or <leader><leader>, or any buffer switch
<C-h>                # back to the panel, move the cursor -> throws
```

**Independent of item 14.** That one is a missing object at a revision across a
rename; this is a wiped buffer and an unguarded autocmd. Same file, separate
fixes. File both together.

---

### 29. UPSTREAM BUG — a checkout's refresh puts an older base back

**Where:** gitsigns, not this config. `lua/gitsigns/git.lua`, the local
`refresh(self, revision)` that `Obj:refresh()` calls with `self.revision`, and
the gitdir watcher in `lua/gitsigns/attach.lua` that calls it.

**Symptom:** found 2026-11-05 by `lua/setup/review_test.lua`. Walking commits
in review mode (`]v`, a checkout then `change_base`), two steps in quick
succession leave a buffer on the *previous* step's base: wrong hunks, and
the statusline falls back to `sha..branch` because the base no longer matches
the review's. Deterministic in the suite with eight buffers attached; never
seen with one buffer and slow steps. Slow git (a big repository) widens the
window.

**Cause:** a checkout changes `.git/HEAD`; the watcher's handler runs
`git_obj:refresh()` for each attached buffer. That reads `self.revision` when
it starts, awaits git, and assigns it back when done (`git.lua:58`). Nothing
locks it against `change_base`, whose `change_revision` writes the same field.
A refresh in flight across a base change restores the old value. Logged in the
failing run, for one buffer (`d4`, `p1`, `p2` are the fixture's commits):

```
change_revision  index -> d4          enter review
change_revision  d4 -> p1             step: base p1   now=p1
refresh          started at d4 ...    now=d4          the watcher, late
change_revision  d4 -> p2             step: base p2   now=p2
refresh          started at d4 ...    now=d4          and again
```

**Worked around** in `setup/review.lua` (The base): a buffer left on a base
review asked for earlier has the base applied again, up to three times per
base asked for, in review and after leaving it. Looked for when a pass ends,
on `GitSignsUpdate`, and two seconds later, since the event only comes when a
buffer's counts change. Public API only, so it stays. Remove the re-applying
when upstream fixes this; the one-pass-at-a-time part answers a second race,
between two `change_base` calls, and stays either way (2026-11-11).

**Do:** file at lewis6991/gitsigns.nvim. Fix candidates upstream: re-read
`self.revision` after the awaits in `refresh`, or take `Obj:lock` in both the
watcher handler and `change_revision`.

**Related, seen once in four suite runs (2026-11-06):** with deleted lines
shown, a base change can race the preview's scheduled flush:
`hunk_preview.lua:130: assertion failed!` from `prepare_removed_source`,
which asserts `bcache.compare_text`, nil while `change_base` has invalidated
the buffer and not yet refilled it. A scheduled-callback error only: nothing
is left wrong. Same family -- gitsigns' async paths do not lock against each
other. Worth a line in the report.

#### Report, ready to paste

> **Title:** gitdir watcher's refresh can revert a `change_base` made while it
> was running
>
> `Obj:refresh()` passes `self.revision` into the local `refresh(self,
> revision)`, which awaits git and then assigns `self.revision = revision`
> (`git.lua:58`). The gitdir watcher calls it for every attached buffer after
> a checkout. If `change_base` runs while such a refresh is in flight, the
> refresh completes afterwards and writes the earlier revision back, so the
> buffer silently returns to the previous base.
>
> **Repro** (gitsigns 4bcd991, Neovim 0.12.6): with several buffers attached,
> `git checkout --detach <commit>` then `require("gitsigns").change_base(<sha>,
> true)`, twice within ~200ms with different shas. Some buffers end on the
> first sha. Wrapping `Obj.change_revision` and `Obj.refresh` to log their
> writes shows the refresh's late assignment.
>
> **Expected:** the base set last wins. Re-reading `self.revision` after the
> awaits in `refresh`, or holding `Obj:lock` in both the watcher handler and
> `change_revision`, would do it.

---

### 30. Review mode: walk the commits in a worktree instead of moving HEAD

**Where:** `lua/setup/review.lua`, the Walk section and everything that
exists because of it.

**Why:** Checking out is the one thing review mode does to the repository,
and most of the module's weight is the consequence: four guards (unsaved
edits, a dirty tree, an operation in progress, a HEAD moved by hand), the
record in `stdpath("state")` with its pid check, the `VimLeavePre` prompt, and
the offers to run `git stash` or `git switch`. A `git worktree add --detach
<commit>` under `stdpath("cache")`, with `:cd` into it for the walk, would
leave HEAD and the working tree alone: nothing to guard, nothing to record,
and leaving would remove the worktree. The language server and the pickers
would see the commit's tree through the cwd, as they do now.

**The cost, found 2026-11-06:** untracked dependencies are not in a worktree.
Reading loses nothing. Running the commit does: `.venv` is absent, so
`setup/lsp.lua`'s detection falls back to `VIRTUAL_ENV` (export it in the
pane) and `uv run` would build a venv there; `node_modules` is absent. Ruby
loses nothing: gems live per rbenv Ruby, and the 2.7 path uses the standalone
bundle anyway. When that matters: verifying a commit's claim by running the
test it adds, bisecting which commit broke a test, running a script at that
commit. The current design chose a real checkout for exactly those; how often
they happen mid-walk is the question.

**Do:** Decide whether tests-on-a-commit is a walk-time need or a "cd to the
worktree in a pane" need. If the latter, prototype: `worktree add`, `:cd`,
`gitsigns` base as today, `worktree remove` on leaving, and measure what the
guards section shrinks to.

---

### 34. which-key shows its preset wording over our fold keys

**Where:** `lua/setup/keymaps.lua`, `read_presets()`.

**Why:** Found 2026-11-24 while reviewing a branch. Our own wording replaces
a preset's only for keys in `M.labels` (`zr`). For keys in `M.maps` the
preset label is still added, and wins in the popup over the mapping's desc:

| key | shown (which-key's preset) | ours (the mapping's desc) |
|---|---|---|
| `zc` | `[c]lose fold under cursor` | `[c]lose fold` |
| `zC` | `[C]lose all folds under cursor` | `[C]lose fold and those containing it` |
| `za` | `Toggle fold under cursor` | `Toggle fold` |
| `zA` | `Toggle [A]ll folds under cursor` | `Toggle fold, [A]s zC or zO` |
| `zm` | `Fold [m]ore` | `[m]ask one more level (fold more)` |
| `zM` | `Close all folds` | `[M]ask all` |
| `zR` | `Open all folds` | `[R]eveal all` |

So the mask / reveal mnemonics never show, and `zC`'s preset text is wrong:
it closes the fold and those containing it, not the ones under the cursor.
These seven are the only overlap between `M.maps` and the presets.

Once ours show, `zA`'s has a false mnemonic: `with_mnemonic` brackets the
first word starting with the key's letter, here "as". Reword the label, or
write its brackets by hand.

**Do:** In `read_presets()`, skip a preset entry for a key `M.maps` maps in
that mode, so which-key falls back to the mapping's own (bracketed) desc.
Check the popup then shows it; not yet verified.

---

### 35. which-key shows ftplugin mappings as their raw right-hand side

**Where:** Neovim's Vimscript ftplugins (`$VIMRUNTIME/ftplugin/ruby.vim:195-245`
and others); nothing in this config labels them.

**Why:** Found 2026-11-24 in a Ruby buffer: the `g` popup lists `g]` and
`g<C-]>` as `<SNR>32_:exe "tselect <SNR>32_<lt>ctag>"<SNR>32_tagzv`. These
ftplugins map buffer-local keys with no description, and which-key shows the
right-hand side in its place. Per filetype (checked headless on 0.12.6):

- ruby: `[m ]m [M ]M` (method start/end), `[[ ]] [] ][` (class/module),
  text objects `im am iM aM`, tag jumps `<C-]> g] g<C-]>` and their
  `<C-w>` forms (`] <C-]> g] g<C-]> } g}`), `gf <C-w>f <C-w><C-f> <C-w>gf`.
- python: `[m ]m [M ]M [[ ]] [] ][`, normal, visual and operator-pending.
- vim: `[[ ]] [] ][ [" ]"`.
- lua, markdown (normal mode), sh, yaml, json: none. Markdown's visual
  `[[ ]]` are bare.

The ruby ones are worth having: method and class navigation, and `<C-]>` on
`Foo::Bar` or `valid?` takes the whole name. With an LSP attached `:tag`
goes through its `'tagfunc'`, so they still reach the server.

**Do:** Decide between:

1. Label them: a table of labels per filetype, added buffer-local on
   `FileType` (which-key's `buffer` field). Keeps the keys and teaches them;
   a list to keep in step with the ftplugins.
2. which-key's `filter` option: hide mappings with no description. Generic,
   no list, but hides `]m` and friends, which then go unlearned.
3. `g:no_plugin_maps` (or `g:no_ruby_maps` etc.): drop the mappings
   altogether. Loses the navigation.

Leaning to 1 for ruby and python, perhaps with 2 as the fallback for the
rest.

---

### 36. `]q` / `[q` land inside closed folds

**Where:** Neovim's default `]q` family (`$VIMRUNTIME/lua/vim/_core/defaults.lua:300-345`);
nothing in this config.

**Why:** Found 2026-11-24 while reviewing. `]c` / `[c` open the folds around
the hunk they reach (gitsigns runs `foldopen!`); `]q` / `[q` leave the cursor
on a closed fold. `'foldopen'` does include `quickfix`, so a typed `:cnext`
opens them, but the option is ignored inside a mapping: "When the command is
part of a mapping this option is not used. Add the |zv| command to the
mapping" (`:help 'foldopen'`). Core's `]q` is a mapping running `:cnext`, so
it never opens folds. The same holds for `[Q ]Q [<C-Q> ]<C-Q>` and the
location list's `[l ]l [L ]L [<C-L> ]<C-L>`. `]d` / `]e` / `]w` are fine:
`vim.diagnostic.jump()` runs `normal! zv` itself (`diagnostic.lua:1232`).

**Do:** Wrap those defaults rather than redefine them: take each one's
callback from `maparg()`, map the key to call it and then `normal! zv`,
keeping core's desc and error handling. A loop over the key list, somewhere
near `options.lua`'s fold settings or in `setup/keymaps.lua`. Check counts
(`3]q`) and the end-of-list error still behave. Possibly an upstream report
too: the defaults could honour `'foldopen'` themselves.

---

### 37. "Before" and "after" modes beside the inline diff

**Where:** `lua/setup/git.lua`, next to `inline_diff()` (`<leader>ugd`).

**Why:** Asked for 2026-11-24 while reviewing. The inline diff shows both
sides at once: removed lines and words in red, added ones on green. Two more
views of the same hunks, as I understand the ask (not yet confirmed): **before**,
the file as the base has it, with what the change removed marked and what it
added hidden; **after**, the file as it is, with what was added marked and
nothing of the removed text shown. A toggle that steps through the three,
or a key each.

**Do:** Investigate how, then decide. Unchecked leads:

- after: the inline diff without the removed lines (virtual lines) and the
  removed words, keeping the added lines' and words' backgrounds.
- before: the removed lines as virtual lines, the added lines hidden.
  Hiding real lines may be possible with an extmark's `conceal_lines` (check
  it exists in 0.12 and how the cursor and folds treat concealed lines),
  else folds; or show the base revision itself (`:Gitsigns show`, which
  opens it as a read-only buffer) with its own highlighting.
- How either behaves with editing, `]c`, staging and review mode, which
  switches the inline diff on today.

---

### 38. Review mode, driven by an agent over the socket

**Where:** `lua/setup/review.lua`: `move()` (the first checkout's question),
and the base pass (`run_pass()`, `change_base`).

**Why:** Reported 2026-11-26 by a Claude session that drives this Neovim over
its socket (`nvim --server <sock> --remote-expr ...`) to set up reviews. Two
problems:

1. **The first checkout asks, and an agent can't answer.** `go_to(rev)` and
   `step(dir)` go through `move()`, which on a review's first checkout asks
   through `confirm()` ("Now: `git switch --detach <sha>`. Run?") and records
   the answer in the module-local `state.confirmed`. Over the socket a direct
   call blocks `--remote-expr` until you answer in Neovim; `vim.schedule`
   moves the prompt to you; answering with `--remote-send` keystrokes is
   ruled out (in insert mode they become text); and nothing outside the
   module can set the flag. So an agent can't take a review to a commit even
   when you've approved the checkout in chat. Checked in the code.
2. **The base can miss a buffer that's still attaching.** Opening a file
   (`execute('drop ...')`) and running `:Review` in back-to-back calls left
   that buffer comparing against HEAD (`git_obj.revision` nil, 0 hunks) while
   gitsigns' global base was the merge-base, until `change_base(<base>, true)`
   was run again. Waiting ~3 s between the two avoided it. Not reproduced
   here; by hand it could happen too, just less likely.

**Do:** Weigh, with you:

- For 1: an option on `go_to` / `step` that takes the checkout as approved,
  or an agent-facing entry point that does; how that keeps the question for
  people pressing `]v`, and what still guards the refusals (`blocked()`).
- For 2: reproduce first; then re-apply the base to buffers that attach
  after the pass (e.g. on gitsigns' attach), rather than once at entry.

---

### 39. Scrolling drags the cursor along

**Where:** `lua/options.lua` (`scrolloff = 10`); Neovim itself.

**Why:** Asked for 2026-12-01: scroll away (wheel, `<C-e>`, `<C-d>`) without
the cursor having to stay on screen, as in other editors. Neovim can't: "If
the cursor position is moved off of the window, the cursor is moved onto the
window (with 'scrolloff' screen lines around it)" (`:help scroll.txt`, top);
there is no option to let it go. Our `scrolloff = 10` makes it move ten lines
sooner than it would.

**Do:** Look for the closest approximation, e.g.:

- a way back: remember where the cursor was when a scroll moved it
  (`WinScrolled`), and a key, or the first edit or motion, that returns
  there and scrolls it into view;
- a smaller `scrolloff`, or none while scrolling with the mouse;
- what other people do (plugins faking a detached cursor), weighed against
  this config's few-dependencies rule.

---

### 40. Ruby: `grr` misses calls made through a symbol

**Where:** `lua/setup/lsp.lua` (ruby-lsp), `<leader>fR`; maybe a new fallback.

**Why:** Asked for 2026-12-03. `grr` on a Ruby method lists its direct calls
but not those that name it by symbol, a common Rails pattern:
`before_action :authorize`, `after_commit :sync`, `validate :check_x`,
`send(:foo)`, `delegate :foo, to:`, `alias_method`. The cheatsheet already
says to grep for these (`<leader>fw`), but that's a second step you have to
remember.

**Do:** Investigate, then decide:

- whether ruby-lsp (0.26.11 here) or its Rails add-on (`ruby-lsp-rails`)
  report symbol references, and in which setups. The Ruby 2.7 projects run
  ruby-lsp against the standalone bundle in `ruby-lsp/Gemfile`, where the
  project's gems (Rails included) aren't indexed, so an add-on may not load
  there at all;
- if not, merging grep hits for `:name` (word-bounded, plus `"name"`) into
  the references list, marked as textual, in `grr`'s quickfix and
  `<leader>fR`'s picker, without redefining core's `grr`;
- the cost of false positives on common names, and whether this belongs to
  Ruby only.

---

### 41. Per-filetype settings: FileType autocmds or ftplugins

**Where:** the FileType autocmds in `lua/setup/*.lua` (`git.lua`'s RuboCop,
`help.lua`'s `q`, `treesitter.lua`'s start); a possible `after/ftplugin/`.

**Why:** Asked for 2026-12-19. Per-filetype settings live in FileType
autocmds spread across `setup/`, not in `ftplugin/<filetype>.lua` files,
which is Neovim's own mechanism for them (`:help ftplugin`): a file per
filetype, run whenever a buffer gets that filetype, with `b:undo_ftplugin`
cleaning up when it changes. No reason is recorded, and no `after/` or
`ftplugin/` directory ever existed in the history. It isn't lazy loading: the
config has none. A guess: the README's layout says behaviour lives in
`options.lua` plus `setup/`, and an ftplugin directory would be one more
place to look.

**Do:** Brainstorm with me and decide: keep the autocmds, move per-filetype
settings to `after/ftplugin/`, or a rule for which goes where. Weigh one
place per filetype against one place per feature, the undo on a filetype
change that autocmds don't do, and the README's layout. Record the decision
in `docs/decisions.md` either way.

## tmux

Paths are relative to `config/modules/common/tmux/.config/tmux/`. Of items
1-8, all but these two are closed: the next is 9.

### 7. Pane resizing has arrow keys only, no hjkl

**Where:** tmux's default bindings; nothing in `tmux.conf` touches them.

**Why:** Found 2026-11-24. The arrows after the prefix come in three
defaults, all repeatable (`-r`, within `repeat-time`, 500 ms):

| keys | does |
|---|---|
| `Pref ←↓↑→` | select the pane |
| `Pref C-←↓↑→` | resize by 1 cell |
| `Pref M-←↓↑→` | resize by 5 cells |

`M-a` is the prefix, so with Alt still held from it the arrows arrive as
`M-←` etc. and resize: how it was found, Alt held, expecting hjkl to do the
same. None of this has an hjkl twin, unlike pane focus and swapping (`M-hjkl`,
`M-S-HJKL`, which take no prefix). After the prefix, `h` is the config's
help popup, `k` clears the pane and `l` is the default `last-window`; `j`
and every `C-` and `M-` variant of the four are free.

In 3.8 the defaults wrap each resize in an `if-shell` on
`#{floating_pane_flag}` (a floating pane resizes the other way round), as
`tmux list-keys -T prefix C-Up` shows. A twin should copy that, not plain
`resize-pane`.

**Do:** Decide which tiers to mirror. At least `Pref M-hjkl` (5 cells, the
Alt-held case, with nothing to displace); maybe `Pref C-hjkl` (1 cell), both
`-r`, copying the defaults' commands. Plain `Pref hjkl` would displace the
help popup, clear and `last-window`, and select panes, which `M-hjkl`
already does without the prefix. Test both resize directions on a floating
pane.

---

### 8. Mouse selection and copying, closer to ordinary apps

**Where:** `tmux.conf`, Copy mode settings; Ghostty's `super+c`
(`../ghostty/config`).

**Why:** Asked for 2026-12-01: selecting and copying with the mouse should
feel more like a normal UI app. Today (checked on the live server):

- Dragging enters copy mode and selects; releasing keeps the selection and
  copies nothing (our `MouseDragEnd1Pane stop-selection`). `y` copies and
  leaves copy mode, Esc leaves without copying, a click clears the
  selection.
- Double and triple click are tmux's defaults: select a word or line, then
  `copy-pipe-and-cancel` 0.3 s later, so they copy and leave copy mode. That
  contradicts the config's own comment ("the mouse never copies and never
  leaves copy mode").
- Copies reach the system clipboard through OSC 52 (`set-clipboard
  external`, no `copy-command`).
- Cmd+C is Ghostty's `copy_to_clipboard`, which copies Ghostty's own
  selection, not tmux's. Ghostty keeps Shift+drag for its own selection
  (`mouse-shift-capture = false`, the default) unless the program asks
  otherwise with `XTSHIFTESCAPE`; whether tmux does is unchecked. A
  Ghostty selection also ignores pane borders and tmux's scrollback.

**Do:** Decide the model, then bind it. Likely pieces: Cmd+C copying tmux's
selection when one is active (Ghostty sending a key tmux binds in
copy mode, or Ghostty's own selection with Shift as the documented way);
whether releasing a drag copies (as on Linux) or only Cmd+C does (as on
macOS); double and triple click consistent with whichever; staying in copy
mode after copying, so the scrollback position isn't lost; and the clash with
the comment either way.

## claude

### 1. AGENTS.md: generic sections on how to deal with git, docker, etc.

**Where:** `config/modules/common/agents/AGENTS.md`, linked as
`~/.claude/CLAUDE.md` and opencode's `AGENTS.md`.

**Do:** Check it has a generic section for each tool an agent commonly has to
deal with: git, docker, and so on. Today only git has one ("Working with git",
under Access and Boundaries).

---

### 2. n-nvim: act freely while I'm elsewhere, ask while I'm in nvim

**Where:** `config/modules/common/claude/.claude/skills/n-nvim/SKILL.md`,
"Their editor".

**Why:** Asked for 2026-11-26. The agent drives the session's nvim over its
socket while I may be using that same nvim. When I'm not looking at it, it
can do whatever the task needs; when I am, its changes (opening files,
moving the cursor, reloading) collide with what I'm doing. Then it should
ask instead, in a way that doesn't break its train of thought. How is to be
brainstormed; one idea is Claude Code's structured question with options,
rather than stopping on a free-text reply.

The skill has the cheap half since 2026-12-19: before changing what I see
it reads `mode(1)` and the unsaved buffers, and asks when I'm typing or in a
prompt. Whether I'm looking at nvim at all is still not checked.

**Do:** Define "focused" and how the agent checks it, then write the rule
into the skill. Leads, partly checked:

- tmux: the pane holding nvim is found by matching nvim's tty
  (`--remote-expr` on `nvim_get_api_info` / `getpid()`, then `ps`) against
  `#{pane_tty}`. Focused if that pane is the active one of the active window
  of a session whose client is focused: tmux 3.8's `#{client_flags}` has
  `focused` (seen live, thanks to `focus-events on`).
- nvim itself: Neovim has `FocusGained` / `FocusLost` but no way to ask for
  the current state, so the config would record it (a global set by those
  autocmds) for `--remote-expr` to read. Also worth reading: `mode()`
  (insert, a command line or a pending prompt means I'm mid-action).
- Without tmux (nvim straight in a terminal), only nvim's own record works.
- What counts as conflicting: probably anything that changes the window or
  buffer I'm in; reading state (`getbufvar`, buffer lines) never needs to ask.

---

### 3. A "prepare for compaction" command

**Where:** a new command under `config/modules/common/claude/.claude/commands/`;
`skills/n-plan-cleanup/SKILL.md` ends with the same operation for its own case.

**Why:** Asked for 2026-11-26. I type it by hand in most long sessions: about
15 times between 2026-09-28 and 2026-11-26 across the hatchet, shell-config
and personal projects (read from the session transcripts, my messages and the
agents' replies). The asks, which have converged:

1. **Persist.** Bring the ledger, plan, docs, notes and memories up to date,
   correct as of today, consistent internally and with each other; keep any
   documentation that will be useful later; code and docs consistent.
2. **Summarize** where we are and what's ahead: done, next steps, what is
   waiting on me and on others.
3. **Hand me a `/compact` prompt** that keeps what the files don't hold, aimed
   at a named next step ("another run of /n-review-cycle", "the report for
   ..."), above all proposals awaiting my answer and drafts not yet used.
   Sometimes I compact only part of the conversation ("from before this
   message", "the last part, where we drafted the comms").

The `/compact` lines that worked best had the same shape: what the session is
for; what to read first (memory, scratchpad, ledger, by path); repo and branch
state at compaction (commits, pushed or not); next steps; my open decisions;
proposals and drafts awaiting me; how we work in this session. Plus "preserve
verbatim ids, hashes, paths, numbers, decisions and who made them; drop tool
output and dead ends", in one fenced block to paste.

After compacting I usually send a second, matching message: "ok just
compacted, thoroughly read the PRs, diffs, ledger, plan, notes, memories and
whatever else you need; dig deep, validate everything". A resume half,
perhaps.

**Do:** Design it with me:

- One command or a pair (prepare / resume); how it relates to `n-hi-again`,
  which covers coming back after a break.
- Arguments: the next step the compaction is for, and optionally where the
  partial compaction starts.
- What it must never put in the `/compact` line: anything sensitive (tokens,
  credentials, personal data); the line goes into the summary as is.
- Whether `n-plan-cleanup` then calls it instead of carrying its own wording.

---

### 4. n-review-cycle's commit plan and `--autosquash`

**Where:** `config/modules/common/claude/.claude/commands/n-review-cycle.md`,
Phase 4's commit plan and Phase 5.

**Why:** Asked for 2026-11-26: the commit plan at the end of a cycle may use
`git rebase --autosquash`. The command already names it as one of two routes
(`:60`: "fold the fixes into the commits they correct (as fixups,
autosquashed from `<start>` with a non-interactive rebase, ...), or add them
as new commits on top").

**Do:** Discuss what should change: whether autosquash becomes the default
route when the commits aren't on a remote (or have no reviews yet); spelling
out the mechanics so applying the plan is mechanical (`git commit
--fixup=<sha>` per fix, `--fixup=amend:<sha>` or `--fixup=reword:<sha>` where
a message changes, then `git rebase --autosquash <start>`, which needs no
`-i`: checked in 2.56's `git help rebase`); and how the plan
shows it to me before it runs.
