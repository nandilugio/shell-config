# FINAL DECISIONS — nvim 0.12.5 config rebuild
Agreed with user 2026-09-10. Companions: keymaps.md · language-servers.md ·
research-plugins.md · research-keybindings.md

## GUIDING PRINCIPLES (user's words)
- "small, do one thing right, mostly done, very little churn and surface for vulnerabilities"
- "avoid big things changing every day", "reliable and reproducible for years"
- "prefer built-ins over plugins"
- **PORTABILITY**: "install nvim on a server, pull my config and have something workable
  without installing any other tool" => ALL external deps must be OPTIONAL, with graceful
  degradation. Same keys, less power.
- tmux is the base of the workflow, but must NOT be a hard dependency of the nvim config.

## FINAL PLUGIN LIST — 8 (from 24), then 7 (lazydev dropped 2026-11-04, see below), then 6 (vimwiki dropped 2026-11-14: not used)
1. nvim-lspconfig   — DATA ONLY (415 server configs). Never require() it.
2. nvim-treesitter  — `main` branch (master is frozen/0.11-scoped). Needs tree-sitter-cli.
3. gitsigns.nvim    — zero deps; ambient git layer (signs, ]c/[c, stage hunk, blame)
4. fzf-lua          — zero Lua deps, no build step; wraps the `fzf` binary
5. mini.files       — file browser (standalone repo, NOT the mini.nvim monorepo)
6. lazydev.nvim     — lua_ls knows the nvim API (user edits nvim config)
7. which-key.nvim   — KEEP: user is deliberately relearning a new scheme; 7 commits/yr
8. vimwiki          — personal notes. DROPPED 2026-11-14: not used

## DROPPED (16)
mason.nvim, mason-lspconfig, mason-tool-installer  -> uv/brew/gem + vim.lsp.enable()
telescope + telescope-fzf-native + telescope-ui-select -> fzf-lua (also provides vim.ui.select)
plenary.nvim            -> built-in vim.system / vim.fs / vim.iter
LuaSnip                 -> built-in vim.snippet
mini.nvim (monorepo)    -> built-in statusline (+ standalone mini.files)
fidget.nvim             -> built-in statusline (vim.ui.progress_status + busy indicator)
save.nvim               -> nothing (PRIORITY REMOVAL: unmaintained since 2024-02, unknown
                           author, runs on every text change, owns <F4>)
todo-comments           -> :grep TODO / fzf-lua grep
nvim-web-devicons       -> nothing
nvim-treesitter-textobjects -> nothing. ]f/[f, af/if, ac/ic are gone; core's an/in select
                           syntax nodes. Re-add (main branch) if missed.
render-markdown         -> DROPPED: collides with vimwiki; syntax colour comes from treesitter
                           anyway. Re-add later if concealment is missed.
                           SETTLED 2026-09-15: concealment was never the gap; table alignment
                           was. lua/mdtable does that in ~400 lines. See the markdown section.
guess-indent            -> .editorconfig (built-in support)
lazy.nvim               -> vim.pack (AFTER the cull; see below)
conform.nvim            -> not needed; LSP formatting via 'formatexpr'
stylua                  -> DROPPED per user; lua_ls formats
colorscheme plugin      -> NEVER NEEDED
netrw                   -> DISABLE (vim.g.loaded_netrwPlugin = 1); mini.files replaces it

## KEY DECISIONS + RATIONALE
### Plugin manager: vim.pack (built-in), after the cull
Verified end-to-end: installs on first run, require-able immediately, committable lockfile
with pinned revs at <config>/nvim-pack-lock.json. No lazy-loading (only real tradeoff).
BONUS: because it's just a function call, conditional loading is trivial —
  if vim.fn.executable('fzf') == 1 then vim.pack.add{...} end
lazy.nvim's declarative spec makes that clumsier. Portability requirement ARGUES FOR vim.pack.
Sequence: cull to 8 first, measure startup (now ~55ms w/ lazy-loading; clean nvim ~6ms), then migrate.

### Completion: BUILT-IN, drop blink.cmp
completeopt=menu,menuone,popup,noselect,fuzzy + vim.lsp.completion.enable()
=> LSP, snippets, auto-imports, fuzzy matching, accept with <C-y>
(<C-y> is the same key blink's `default` preset uses => ZERO retraining)
Drops the churniest dependency (197 commits/yr, 15k LOC) + the LuaSnip dep.

REVISED 2026-09-14, after a few days of use: MANUAL, not automatic.
'autocomplete' is off. Tried it on with autocompletedelay=500; a menu that
appears while you are still thinking interrupts more than it helps.
- Off is the DEFAULT in both editors. The option originated in **Vim**
  (patch 9.1.1590, 2025-07-25, Girish Palya); nvim ported it. Neither enables it.
  vim.lsp.completion.enable() likewise defaults autotrigger=false.
- Costs nothing: autotrigger only adds an InsertCharPre autocmd
  ($VIMRUNTIME/lua/vim/lsp/completion.lua:1175). Omnifunc, <C-y> side effects,
  snippets and auto-imports are all outside that branch.
- Also removes a documented wart: with 'autocomplete' ON, :h ins-autocompletion
  says you must press <C-e> before i_CTRL-N behaves.
- The completeopt flags become fully live again. The docs' claim that only
  fuzzy/longest/popup/preinsert/preview matter is scoped to autocomplete=ON —
  that sentence is what misled an earlier trim to "popup,fuzzy" and broke typing.
TRIGGER KEY: <C-Space>, mapped to <C-n>. Verified as the cross-editor standard
(VS Code, Zed, RubyMine, Sublime, blink.cmp, nvim-cmp, kickstart/LazyVim/
AstroNvim/NvChad). Helix is the outlier at <C-x>. The NUL-collision folklore was
TESTED, not assumed: raw 0x00 fires the <C-Space> mapping (not <Nul>) under
xterm-256color and screen-256color, and through tmux 3.5a. Caveats: real Vim
still needs <C-@>, Windows terminals have open bugs, macOS may claim it for
input-source switching. <C-n>/<C-x><C-o> stay as the unambiguous fallbacks.
NOT copied from the "manual-only gurus" folklore — checked, and ThePrimeagen,
TJ DeVries and folke all leave autocompletion ON. This is a personal preference,
landing on the editors' own default.

### Command line: MANUAL too (revised 2026-09-14)
Was: wildtrigger() on CmdlineChanged + wildmode=noselect:lastused,full, i.e. the
menu appeared as you typed (the recipe from :h cmdline-autocompletion).
Now: no autocmd; <Tab> opens the menu, which is Vim's default AND every shell's.
wildmode=full:lastused — "noselect" was there so <CR> would not accept a
preselected match while the menu auto-showed; with <Tab> as the trigger it would
just cost a second <Tab> to pick the first match. wildoptions keeps pum+fuzzy.
Separate mechanism from insert mode: :h completeopt says it does not apply to
cmdline-completion; 'wildoptions'/'wildmode' govern it.

### Markdown tables: LOCAL PLUGIN (lua/mdtable), not render-markdown
Added 2026-09-15, settling the "re-add later if concealment is missed" note above.
What was missed was not concealment but alignment, which conceal cannot do: it removes
characters, and alignment needs them added. ~400 lines of dependency-free Lua instead of
render-markdown (1.4M, 10,790 LOC, 99 commits/yr) for one feature out of many.
Two halves: render (<leader>um) pads with inline virt_text, file untouched; align
(<LocalLeader>t) rewrites the table under the cursor. NOT enabled for vimwiki, and that
exclusion is passed from init.lua, not baked into the plugin.
Design notes, measurements and the bug history: lua/mdtable/DESIGN.md

### Statusline: BUILT-IN. Colorscheme: BUILT-IN default (user likes the grey/green they have).
0.12 default statusline already shows filename, modified/RO, LSP progress, ◐ busy indicator,
diagnostic counts, ruler.
CORRECTION 2026-11-06: "LSP progress" was wrong about Neovim. The default line's
vim.ui.progress_status() listens to the Progress event, which the LSP client never
raises (0.12.6: $/progress only raises LspProgress), and ◐ is the 'busy' option, which
no server sets either. Dropping fidget had left nothing showing ruby-lsp index its
thousands of files. setup/statusline.lua now keeps the latest LspProgress title and
percentage per client and shows it before the server names.

### File browser: mini.files (user explicitly wants a browser AND a fuzzy finder — different
jobs: "what's in here" vs "where is X")
NOT netrw: live RCE path in this build (GHSA-crm5-rh6j-2c7c) — autoload/netrw.vim:2905 writes
dir names UNESCAPED into single-quoted vimscript in .netrwhist, and NetrwBookHistRead SOURCES
it at startup. Fix not in 0.12.5 (it landed in 0.12.6, 2026-10-09, as vim patch 9.2.0495;
the other two reasons stand). Plus core is dismantling netrw (#32280) and 0.13's dir.lua
replacement is READ-ONLY BY DESIGN (file manipulation permanently out of core scope).
NOT oil.nvim: 2 open MAINTAINER-UNACKNOWLEDGED double-free crashes on delete (#761, #768),
one credible data-loss (deleted a project tree incl. .git).
mini.files settings: use_as_default_explorer=true (takes over :Ex), permanent_delete=FALSE (trash).
Defaults are vim-idiomatic: h/l in-out, q close, m/' marks, = synchronize, g? help.

### Fuzzy finder: fzf-lua
Replaces 4 plugins (~20k LOC + a C build) with 1 (zero Lua deps, no build).
Reads $FZF_DEFAULT_OPTS; optional fzf-tmux popup (fzf_tmux_opts, OFF by default).
HARD DEP: the `fzf` binary. tmux is NOT a dep.
Counterargument accepted: 508 commits/yr (highest measured). mini.pick (48/yr) was the
alternative; chose fzf-lua for the fzf/tmux convergence with the existing workflow.
CORRECTION recorded: "telescope is in maintenance mode" is MISATTRIBUTED — no maintainer said
it. Case against telescope = deps + LOC, not abandonment.

### Formatting: no plugin, and NO format-on-save initially
0.12 sets 'formatexpr' => `gq` formats via LSP, zero config. <leader>= for whole buffer.
"ruff/rubocop vs LSP formatting" is a FALSE CHOICE — LSP is the transport, ruff/rubocop are
what sits behind it. Deliberately manual because work agreements are loose: never reformat a
file the team hasn't agreed to reformat. Enabling later = one autocmd.

### Linting: nothing. ruff server + ruby-lsp publish diagnostics over LSP into vim.diagnostic.

### GRACEFUL DEGRADATION TABLE (the portability requirement)
| feature      | needs                        | fallback on a bare box                |
| fzf-lua      | `fzf` binary                 | :find (path+=**, wildmenu) / :grep, SAME KEYS |
| treesitter   | C compiler + tree-sitter-cli | built-in regex syntax highlighting     |
| LSP          | the server binary            | <C-]> via tags, <C-n> keyword completion |
| gitsigns     | `git`                        | nothing lost outside a repo            |
| mini.files   | nothing (pure lua)           | —                                      |
| which-key    | nothing (pure lua)           | —                                      |
Needs NOTHING: whole keymap layer, built-in completion, statusline, colorscheme, mini.files.

## LANGUAGE SERVERS
Python (MAIN): pyright + ruff server   -> `uv tool install`
  (NOTE: PyPI pyright is a Node wrapper — user has node v26.4.0 so OK;
   brew install pyright or uv tool install basedpyright avoid Node)
  ty: DO NOT ADOPT (0.0.x, beta, 94 releases/yr). Revisit at 1.0. pyrefly: revisit when calmer.
  venv detection: NO PLUGIN — ~20 lines with before_init (root_dir resolved there):
  VIRTUAL_ENV -> CONDA_PREFIX -> .venv -> venv. uv puts .venv in project root => common case covered.
  REJECT venv-selector.nvim (dormant, ~0 commits/12mo).
  Debugging: SKIP nvim-dap. breakpoint()/PYTHONBREAKPOINT=ipdb.set_trace in a tmux pane.
Ruby (work, 2.7 -> 3 soon): see the Ruby section in language-servers.md — SOLVED + tested on the
  real work repo. ruby-lsp 0.26.11 under 3.3.9 + BUNDLE_GEMFILE=<standalone> ; 2941 project
  files indexed. rubocop 1.28.2 works natively on 2.7 => reach it via built-in compiler/rubocop.vim
  into quickfix. Zero config changes at Ruby 3 migration.
Lua (tertiary): lua_ls + lazydev. No stylua.
  REVISED 2026-11-04: lazydev DROPPED. It was never setup() -- found in a review,
  lua_ls had no workspace library the whole time (client.settings.Lua.workspace was
  nil after attach). What it does lazily, $VIMRUNTIME plus luv's stubs as
  workspace.library does in two lines of lua_ls settings, so no plugin.

## Done during implementation
1. save.nvim removed; replaced by a built-in toggle on <leader>oa. <F4> freed.
   MOVED 2026-11-04 to <leader>ua: it is a setting, and <leader>u is where settings
   toggle; <leader>o keeps the actions (whitespace, wiki; the cheatsheet
   moved to <leader>? on 2026-11-06).
2. The dead mason-lspconfig `handlers` block replaced by vim.lsp.config/enable.
   (It had been silently discarding the lua_ls settings.)
3. `rbenv global` left alone — NOT needed. For Ruby < 3 projects the config finds
   the newest rbenv Ruby >= 3 that has ruby-lsp installed (nothing pinned), so the
   global stays `system`.
4. nvim-treesitter migrated master -> main; tree-sitter-cli installed via brew
   (note: the CLI is the `tree-sitter-cli` formula, not `tree-sitter`).
5. `.ruby-lsp/` added to config/home/gitignore_global.
6. Standalone ruby-lsp Gemfile + lock committed at dot_config/nvim/ruby-lsp/.

## Symbols: plain UTF-8, never a Nerd Font
Nerd Font glyphs live in the Unicode private-use area (U+E000-F8FF) and render
as boxes without a patched font — an invisible dependency, and one that breaks
over SSH or in a console. Everything here stays in the Basic Multilingual
Plane, which any monospace font of the last two decades covers:

  gutter      + ~ -        ASCII
              ‾  U+203E    deletion above the first line
              ≃  U+2243    line both changed and partly deleted
              ┆  U+2506    untracked
  statusline  ⇡  U+21E1    ahead of upstream
              ⇣  U+21E3    behind upstream
              ◐  U+25D0    busy (Neovim's own default)

The arrows match the zsh prompt (Pure) and the Claude Code statusline, which
use the same glyphs for the same reason.

`vim.g.have_nerd_font` was dropped with this: nothing needs one, and the only
reader was a which-key option already set to its default.

### Markdown heading depth: SECOND LOCAL PLUGIN (lua/mdheading)
Added 2026-09-16. Colours each heading line by depth, strongest at 1 — markdown
encodes depth in character count, so "######" looks heavier than "#" while meaning
less. Display only; the file is untouched. <leader>uH toggles.
Four distinct shades, not six: a bounded range over fewer steps is the only lever that
widened the gap without costing contrast, so #### and deeper share one colour.
Design notes, measurements and the colour derivation: lua/mdheading/DESIGN.md

### Diagnostics: two toggles, cursor line by default (2026-11-04)
Was: virtual_lines on every line, one <leader>ud cycling all/warn/errors/off,
which filtered the virtual lines only (signs and underlines showed everything).
Now two independent settings (setup/diagnostics.lua):
- scope, <leader>ud: current line -> every line -> none. DEFAULT current line.
  Messages under every line push code around while typing, the user's complaint.
  Current line is virtual_text with current_line=true, at end of line, so the
  view does not move as the cursor does either (virtual_lines current_line would
  insert lines below the cursor on every landing). Long messages truncate there;
  <C-w>d shows them whole. "Every line" keeps virtual_lines: a survey, never cut off.
  Underlines only in "every line" (2026-11-04, after trying it): in the other two
  they marked the whole file while its messages were hidden. Underlining just
  the cursor line would need a custom handler; <C-w>d covers that case.
- severity, <leader>uD: all -> warnings+errors -> errors. Filters messages AND
  underlines. Signs are NEVER filtered, by decision: the gutter must always say
  something is there, so a filter never hides an error's existence.
Review mode (setup/review.lua) sets both: every line, errors only.

### Review mode (2026-11-04) — setup/review.lua, <leader>uR
One toggle between two PRESETS, each a complete set of absolute values (not
save-and-restore): edit is the normal state, named; leaving review always lands
in the same place.
  review: gitsigns base = merge-base · diagnostics every line, errors · basedpyright
          standard · deleted lines, word diff, line blame on · 'write' off
- NO HOSTS: only local git, no gh. On a branch, branch review; on a detached HEAD,
  that commit vs its parent (works when nvim starts detached).
- BASE = the nearest merge-base among develop/master/main and each remote's default
  branch, local and remote. Nearest, not first: a stale local develop loses to a
  fresher origin/develop, a hotfix off master is reviewed against master.
  gitsigns gets the merge-base SHA: given "develop" it would diff against develop's
  TIP (verified it rejects a range like develop...HEAD).
- Git records no "branched from" (the reflog's "Created from" is local and
  expires). A stacked branch's nearer fork is found from the graph -- the
  branch's own first-parent commits, one rev-list -- but a parent and a child
  branch look alike from there, so it is a HINT in the entry message, never a
  prompt. Only shown when the fork is newer than the conventional base, which
  drops a child that forked before develop was merged in.
- :Review toggles, like <leader>uR, so the mode can be left from the command
  line too; :Review <ref> enters or switches the base, and <Tab> offers the
  detected bases first. (Was :ReviewBase with a picker: one command, and
  completion instead of a picker, is one concept fewer.)
- Fetch on entry, never awaited: detached (no terminal for ssh to prompt on),
  GIT_TERMINAL_PROMPT=0, 60s timeout. If it moves the base, switch and say so.
- 'write' off, edits allowed: in review the working tree IS the branch, and a
  saved edit is a hunk the same colour as the author's (gitsigns dims only
  index-staged hunks). The LSP reads buffers, so experiments need no write.
- Staging/resetting refuse whenever the base is not the index (setup/git.lua):
  a hunk is the base's diff, and reset would rewrite the file to the base.
- Statusline: base..head (two dots) for a base set by hand -- what gitsigns
  compares; develop...head (three) only where review set the merge-base.
- Measured on the work monorepo (1524 refs): detection's git calls < 0.2s.
- Two kinds, shown as bR / cR in the statusline. Commit review = HEAD vs its
  parent, placed on a line of history: a feature branch's own commits
  (feature-x~3 4/7, bounded), else a trunk's first-parent line, else none.
  Without a position the label is the comparison itself, master^..master,
  master~3^..master~3 or abc1234^..abc1234: a bare "master" read as if the
  whole branch were under review. A branch with nothing to compare against (master
  in a repo that only commits there) falls back to commit review of its tip,
  NOT to the upstream: that would hide commit review whenever you are ahead,
  and :Review @{u} says it explicitly.
- Messages fit v:echospace: longer raises hit-enter, which ate the next keys.
- 2026-11-05, from the test suite: gitsigns' gitdir watcher can put an older
  base back after a checkout (upstream). keep_base re-applies the
  review's base on the buffer's GitSignsUpdate, once per buffer and base.
  REWORKED 2026-11-11, from traces of a suite failing under load: that one
  re-apply was spent by a second late writer, review's own overlapping
  change_base calls (gitsigns orders no two passes over its buffers), and
  leaving mid-walk had no keeper at all, so a buffer could stay on the
  review's base in edit mode. Now set_base runs one pass at a time, latest
  base only, and a pass is run again when a buffer is astray: on a base
  asked for here earlier, up to three times per base asked for, in review
  and after it. A base set by hand is no reason for a pass (the next pass
  covers it all the same); a hand reset to the index in review is one, the
  index being a base review asks for. Looked for at a pass's end, on
  GitSignsUpdate, and 2s later, as the event only comes when a buffer's
  counts change. One re-apply per review instead of one per buffer, each of
  which re-based every buffer.
- 2026-11-06, checkouts made safe, after a walk was left detached by quitting
  Neovim mid-review: the first checkout of a review asks; HEAD returns home on
  leaving AND on VimLeavePre; steps, leaving and the exit return are all
  REFUSED (never worked around, no carrying changes over) on unsaved edits, a
  dirty tree, an operation in progress (rebase, merge... -- now shared with the
  statusline via setup/git.lua) or a HEAD moved by hand. Exit cannot refuse
  or print (the UI is gone; tested), so a HEAD left away is recorded in
  stdpath("state")/review/ -- outside the repo, no git change -- and reported
  the next time Neovim opens there. Report only, never an automatic checkout.
- 2026-11-06, the same day, refined: messages quote the git commands that
  clear what is in the way (`git stash`, `git rebase --abort`...), and OFFER
  to run them inline, "Run? [y/N]", when one command or chain is the clear
  choice; default yes only when nothing but HEAD changes. Quitting CAN prompt
  (tested: VimLeavePre waits for a key), so a dirty quit says why and offers
  `git stash; git switch <home>`. The record is written on entering, with the
  owner's pid (checked alive AND nvim, against pid reuse): one review per
  repository, and another Neovim is told which one. The startup check does no
  git work unless a record exists, and skips git's own files (commit message,
  rebase todo). Prompts grow 'cmdheight' while waiting: a two-line message
  otherwise raises "Press ENTER", which ate the answer (found on a real
  screen; the test stubs could not see it). Checkouts use `git switch`, so
  the command shown is the command run.
- 2026-11-06, simplified after review against the principles: NO startup
  check (a "no" at quit was just read, a crash shows in the shell prompt,
  entering review still offers the way back); questions are plain confirm()
  (its own "[Y]es, (N)o:" line) instead of growing 'cmdheight' for an inline
  "[y/N]"; and only routine messages (entry, steps, leaving) are cut to fit --
  refusals and warnings carry commands and are meant to be read, so Neovim
  shows them whole with its standard "Press ENTER", and :messages keeps them.
- 2026-11-06, hunk colours: deleted lines and word diff are backgrounds only
  (setup/git.lua), the editor's bg mixed with a red or green tint, so the
  syntax colours gitsigns captures show through and <leader>ub keeps working.
  gitsigns' defaults were DiffDelete fg+bold and reverse video, which hid them.
- 2026-11-10, INLINE DIFF: removed lines, word diff and line backgrounds
  (new) switch as one, setup/git.lua's inline_diff(), from review mode
  and <leader>ugd (ugw dropped): apart they only made half a diff -- word diff
  alone has no red, removed lines alone no red words. One palette for it and
  the <leader>gp popup: a line and a word tint per side, red #3e1216/#6b1a24,
  green #193524/#226432 (dark default), backgrounds only, global; review mode
  only switches displays. Removed lines can't wrap: Neovim truncates virtual
  lines (virt_lines_overflow), so a long prose line is cut at the window edge.
  Line backgrounds are our own, a decoration provider reading
  gitsigns.get_hunks() at each redraw, not gitsigns' linehl: a sign's line
  highlight covers every decoration on the line in Neovim (drawline.c TODO),
  hiding the added words. Not repainted on GitSignsUpdate: that fires only
  when the counts change, and a toggle recomputes the hunks without it.
- 2026-11-10, COMMITS: <leader>gi shows HEAD (the commit under review while
  walking) in a float: `git show --stat --patch --first-parent` (as the signs
  compare: a merge shows no patch otherwise). <leader>gc is fzf-lua's
  git_commits as it comes, preview and keys included. In review mode it is
  given two things: its list, what ]v [v walk plus the whole branch as a range
  entry, titled ("Commits under review: develop...x", or on a trunk "History
  back from x", the whole log); and <CR>, which goes there through the same
  guarded move as a step (review.go_to, which returns what it has to say
  rather than saying it: printed from a picker's action it is wiped as the
  picker closes, so a refusal is shown as a dialog that waits for a key).
  fzf-lua's ctrl-d is unbound there (fzf's own then: delete a character, or
  close on an empty query): fzf-lua's opens its diff picker with this picker's
  options, which list these commits. Outside review, <CR> stays fzf-lua's
  confirmed checkout. 2026-11-13: likewise <leader>gD's ctrl-q in review
  (git.diff_picker), which opens fzf-lua's own commits picker, Enter a
  checkout; unbound in the hunks picker its ctrl-d opens too, as fzf-lua
  hands that the same options. Checked every path then: no key of ours
  reaches a git write in review but these. fzf-lua's generic doors do
  (<leader>f?, <leader>f. resuming a picker opened before, :FzfLua git_*:
  commits, tags and reflog check out, branches switch, status stages and
  resets, stash applies): left as fzf-lua's, since what they do is done by
  hand, and review mode's guards catch it at the next step or leave (HEAD
  moved, changes in the tree). Reworked 2026-11-12 in a review cycle, after own ctrl-d
  and deferred-pick versions each drew new bugs: the standard picker, with
  only what review mode needs.
- A branch with no commits of its own against its base is reviewed as its
  last commit, and entering says so. Merged since, or new with nothing
  committed yet: the graph alone does not always tell, so it is not guessed.
  A merged branch's fork point could be found by walking first parents, as
  git-when-merged does; not needed so far (2026-11-14).
- 2026-11-12, OTHER REPOSITORIES: the base is gitsigns' global one, a commit
  of this repository. A buffer of another repository has no such commit:
  open on entering, it made gitsigns' pass fail, leaving some buffers on the
  base or none ("fatal: not a tree object"). gitsigns already leaves such
  files opened during a review unattached (it attaches them against the
  global base), so the ones open on entering are detached too, and said so,
  and again before every pass: one opened while the first pass runs attaches
  on the index, as gitsigns' default is set only when a pass ends. Leaving
  attaches every file buffer once the index is the base again. Left open: a
  file still attaching as review starts escapes the detach, so that pass can
  fail; the next pass, a step or a toggle, puts it right. Closing it would
  mean waiting on gitsigns' attaches.
  Considered and left: driving gitsigns per buffer, so other repositories
  keep their signs. It drops gitsigns' global default, so each file opened
  would attach on the index and then be moved, and multiplies the pass
  orderings the base keeper already has to put right.
  Also: <leader>gD and its fallback list the review's files against its base
  whichever buffer is current (git.diff_target); they read the current
  buffer's, and a list or another repository's file gave the index or the
  wrong repository.
- Considered and left: gitsigns' :Gitsigns diff panel (2026-09). Its --commit and range forms show read-only
  revision copies, not the working tree review mode promises; its one-revision
  form shows the real files but no message, opens a tab, and does not follow
  ]v, so review mode would have to reopen it at every step. :Gitsigns show
  remains for the full commit as a buffer.
- Tested by lua/setup/review_test.lua against a repository it builds: the
  branch shapes, the walk, the guards, :Review, the fetch. Kept a module, not
  a local plugin: the seam is documented in the header, see there.

### :help for the config's own features (2026-11-05) — doc/config.txt
The cheatsheet says what to press; doc/config.txt says how things behave, as
real Vim help (:help review-mode, :help :Review, <leader>fh); this file says
why. Neovim reads doc/ from every runtimepath entry, the config dir included.
init.lua runs :helptags only when config.txt is newer than doc/tags, which is
gitignored. Index tag is config.txt, not config: :help config is Neovim's own
(starting.txt).

### The plugin contract (2026-11-06) — config/health.lua
What the config touches in each plugin -- functions, commands, highlight
groups, lspconfig's server definitions, the one gitsigns internal -- listed as
DATA in health.lua, checked by :checkhealth config and by
lua/config/health_test.lua. Not a wrapper layer: nearly all of it is public
API, and indirection over a stable API is cost without cover; the one internal
already goes through setup/git.lua's base(). The point is naming a break the
moment a plugin is updated ("gitsigns.toggle_word_diff is gone") rather than
at a keypress days later. The update hook (plugins.lua) says to run it.
Found on the first run: a typo of mine, which is the class of error it is for.
init.lua refuses to load below 0.12 with a message, instead of failing at
vim.pack with one that names nothing.

### Review fixes (2026-11-06) — a read-through against 0.12.6 and the locked plugins
- A keymap FALLBACK must be an Ex command string or a function, never the name
  of a mapping: fallbacks are applied noremap, so "gO" and "grr" never fired.
  <leader>fs / fR / fS now fall back to the vim.lsp.buf functions themselves.
- The override check (health, :KeymapAudit) compared our spellings with Vim's
  (<S-h> is H, <LocalLeader>t is ,t, <C-h> is <C-H>) and so never matched those.
  It now asks maparg() per created mapping; setup/keymaps.lua owns it.
- <S-h>/<S-l> DROPPED: they are H and L, motions the cheatsheet teaches, and
  LazyVim-only. ]b [b and <leader><leader> cover buffers.
- ]e [e ]w [w use on_jump: `float` is deprecated in 0.12 (removed in 0.14).
- vim.pack.add is pcall'd: installing needs git, and a box with neither git
  nor the plugins on disk gets a bare editor rather than an init.lua that stops
  before setup/ and the keymaps.
- The winbar is decided per window on BufWinEnter and attach/detach, not set
  once at attach: a window moving to a plain file lost the band, one coming to
  a code file without a split had none.
- vim.ui.select loads fzf-lua on first use.
- nvim-treesitter's get_installed() without an argument is parsers plus
  queries; asked for "parsers".
- Clipboard, considered and LEFT: 'clipboard' set to unnamedplus disables
  Neovim's automatic OSC 52 fallback, so over SSH or in a cayo guest a yank
  stays in Neovim (one warning per session). The alternative, an OSC 52
  provider, has two costs: the bundled one queries the terminal on every
  paste and waits 10 s for an answer that never comes, so `p` would hang;
  and a guest writing the host's clipboard swaps what gets pasted on the
  host, out of a sandbox meant to contain an agent. Decided 2026-12-08:
  guests stay out of the clipboard, in both directions. What holds that is
  tmux's `set-clipboard external` (tmux.conf): tested on 3.8, it drops a
  pane's OSC 52 writes and queries, while `on` forwards the writes and
  answers queries with the newest buffer (an earlier version of this note
  had `external` forwarding; it doesn't). tmux's copy mode, local to the
  host, is the bridge.
- The vim module rewritten as the scheme's built-in subset for a box with only
  Vim: offline, no plugins, mirrors keymaps.lua by hand. See its header.

### Help in layers (2026-11-06) — which-key, the cheatsheet as help, q
Muscle memory for the scheme is still forming, so the ways to get help were
made to build on one another:
- which-key is TEXT ONLY. Its icons are Nerd Font glyphs and were ON: the
  earlier note that dropping vim.g.have_nerd_font left "a which-key option
  already set to its default" was wrong about the default. Keys are shown as
  Vim writes them.
- Labels carry their mnemonic in brackets, GENERATED in setup/keymaps.lua
  from the key's last letter where it starts a word of the label ("[F]iles",
  "Hunks to [q]uickfix"), so they cannot drift. A label with no such letter
  stays plain; a few were reworded so one exists (]c "Next change (hunk)",
  grx "Execute codelens", <leader>e "Explore files"), and a few bracket by
  hand where the letter is inside a word ("T[y]pe definition").
- The cheatsheet is a HELP FILE, doc/cheatsheet.txt, opened in the float by
  <leader>? (was <leader>oh: help is not mine to reserve). Everything help
  does then works in it: K on a key opens its page, <C-]> follows a link,
  <leader>fh finds its sections, :help cheatsheet-git jumps to one, gO
  outlines it. It opens with the help ladder and how the keys are organised.
  Tested that tag jumps work inside a float; the float sets conceallevel
  itself, which :help's own window would have.
- q closes any help window, as it closes the other windows here.
- DROPPED, against "no duplicate paths": <leader>/ (a second key for
  <leader>fg) and <leader>bd (a namespace holding one key, for :bd).
- Refined the same day, from a first walk through it: the bracket takes the
  key's own case ("[f]iles"; "[b]lame line", "[B]lame file"); which-key sorts
  by key ({ "local", "alphanum" }: groups among the rest, letters before
  symbols) and keeps its default 200ms delay, so a sequence typed without
  hesitating never shows it. Its Nerd Font key glyphs STAY: the terminal's
  font draws them, so they survive SSH, each is one cell wide for Neovim, and
  a plain font costs a box in that cell, not the layout; the per-label
  pictures are off. F2/F12/S-F12 DROPPED, no muscle memory for them to bridge.
  The cheatsheet gained the *cheatsheet* tag (:help cheatsheet had been
  landing on the nearest section) and an index of its sections.
- The four remote-plugin providers (python3, ruby, node, perl) are disabled:
  nothing here is a remote plugin, and :checkhealth had warned about each.
- :checkhealth config warns when fzf or tree-sitter-cli is older than the
  minimum its plugin states (0.53, 0.26.1). The fzf that was here came from
  the old vimrc's vim-plug install into ~/.fzf (0.46, 2024); brew's replaces
  it, and .shell-start.zsh sources `fzf --zsh` instead of ~/.fzf.zsh.
- Later the same day: which-key's own labels for Vim's keys (its presets:
  "gi Go to last insert") get the same brackets, read from its presets module
  and handed back as label-only entries. Not API, so guarded: a reshaped
  module costs the brackets only, and :checkhealth config warns. A learning
  aid, to drop once the keys are familiar. which-key waits a full second.
- And Neovim's own default mappings relabelled where their descriptions were
  written for :map rather than a popup: the bracket family (":cnext"), the
  ":help Y-default" shape, the long diagnostic and gx sentences. The policy
  for the label set is at the top of the block in setup/keymaps.lua.

### Training mode (2026-11-14) — setup/training.lua, <leader>ut
- Other editors' keys stay, by default: arrows by screen line, Left/Right
  across line ends ('whichwrap'), Tab/S-Tab indenting a selection (>gv),
  <C-Space> and Enter in completion, and <leader>- / <leader>| (tmux's split
  keys). They sit on keys Vim leaves idle or that Vim users do not lean on.
- Training mode is for discipline: those keys, plus Home/End, PgUp/PgDn and
  the Shift-arrows (Vim's own, but duplicates of 0 $ <C-f> <C-b> w b), say
  what Vim uses instead and do nothing else. A hint, not a dead key: the
  message is what teaches. Arrows Vim itself uses widely stay (command-line
  history, the completion menu, terminal mode).
- Two complete presets, as review mode: compat at startup, strict on the
  toggle, each writing every key and 'whichwrap', so the way back is exact
  (training_test.lua checks it against a snapshot). One owner per setting:
  training and review own disjoint sets, so they switch in any order.
- The definitions live in the module, not split between keymaps.lua and
  options.lua; keymaps.lua points there. setup/keymaps.lua applies them, so
  labels, :KeymapAudit and :checkhealth config cover them; its record of
  what it created is now one per mode and key, which a swap can replace.
- Session only, off at start. A * after the statusline's mode while on.
- Considered and left out: a nudge after repeated hjkl (what hardtime.nvim
  does), too much for what it buys; the mouse, which would hand the wheel
  to tmux.
- The same day: zr is labelled through which-key (keymaps.lua M.labels,
  replacing the preset's wording) instead of mapped to itself.

### Indentation (2026-11-14) — keymaps.lua <leader>oi, options.lua
- Asked for: managing tabs, spaces and widths without learning the options.
  Neovim already layers the default: options.lua, then each ftplugin's
  style, then a project's .editorconfig (built in, wins over the ftplugin).
  On top, keys under <leader>o, buffer-local: ois{1-9} spaces, oit{1-9}
  tabs shown that wide (0 for 10 in both), oic to convert. No cheatsheet section on the
  options themselves: the keys replace them.
- A key per width (20, generated by a loop) rather than one key waiting for
  a digit: which-key lists them, and there is no input handling of ours.
- oic rewrites only the leading indentation, at its displayed width, so
  nothing moves. Not :retab!, which also turns the spaces inside a string
  or an aligned comment into tabs.
- Defaults: 'softtabstop' -1 (follows 'shiftwidth'; an explicit 2 left
  Backspace removing 2 after :set sw=4), 'tabstop' 8 (Vim's advice: a tab is
  drawn as git, less and GitHub draw it). The cost: go and make indent 8
  wide on screen until oit4.
- The same day: <leader>of picks the buffer's filetype (fzf-lua's filetypes
  picker; :set filetype= with Tab completion without it) and <leader>om sets
  markdown, used for notes. A new unnamed buffer stays without a filetype:
  markdown by default would misread pasted logs, JSON or SQL (_ and * as
  emphasis, # as a heading, pipes as a table), and no other editor does it.

### Conceal on by default (2026-12-19) — setup/conceal.lua, <leader>uc
- Reopens "concealment was never the gap" (render-markdown, above): it became
  one for reading, plans and notes reviewed in this editor. Reading is the
  default and the source comes back on demand.
- Plain options, globally, as Neovim works: 'conceallevel' 2 and
  'concealcursor' "n", so the cursor line hides too while reading, and shows
  its source on the command line (with 'incsearch', the line a search lands
  on). Global rather than markdown-only, which would need a FileType autocmd:
  what else conceals here is JSON's quotes, accepted. Help files set their own
  ("nc"), from Neovim's ftplugin.
- THE SOURCE WHILE WORKING ON THE TEXT: in Insert, Visual and Select mode, and
  during a command run from insert with <C-o>, the window shows everything
  and gets its level back afterwards. 'concealcursor' could only bring back
  the cursor line (or, in Visual, the selection), which left one view for
  reading and a mix of two for working. One rule with the markdown layers
  now: mdtable and mdheading clear in the same modes, so Normal mode is the
  reading view and those are the source. Costs taken to try it: the view
  switches on every v, and a mapping passing through Visual would flash.
- A module, not lines in options.lua: it keeps a level per window
  (w:conceal_reading) and has cases worth a test (i_CTRL-C, turned off first,
  a window split or entered while inserting). The two options moved in with
  it, as 'whichwrap' lives in setup/training.lua.
- <leader>uc flips the current window between 0 and 2, as LazyVim's toggle does;
  the toggle itself keeps nothing. Per window like every other toggle here:
  the markdown layers toggle per buffer, none globally.
- mdtable now measures concealed text (lua/mdtable/DESIGN.md, "CONCEALED TEXT"),
  or tables with bold or links would misalign by default.
- WHOLE LINES ARE NEVER HIDDEN. The markdown queries remove a code block's
  fence lines altogether (conceal_lines). Seen on a real screen: every line
  below them jumped when the source showed, and in the reading view the cursor
  could sit on a line that wasn't drawn, where dd deleted it unseen (a pending
  operator counts as Normal mode). The module switches those patterns off
  (TSQuery:disable_pattern, found by their conceal_lines directive), so fences
  always show. Level 1 keeps the lines too, but puts a space for every hidden
  run and mdtable does not measure it; blanking the fences' text in place
  would need a query file of ours, and was not wanted.
- Known and accepted, seen on a real screen:
  - 'wrap' breaks lines by their full text: one with a long hidden link target
    wraps early and leaves a short row. Neovim's, no option for it.
  - JSON reads without its quotes, so "1" and 1, "true" and true differ only in
    colour.
- Where per-filetype settings belong (FileType autocmds, as here, or
  after/ftplugin/) came up on the way and is in the root TODO.md, nvim 41.
