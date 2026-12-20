# Neovim

A configuration built on Neovim's own features, with keybindings chosen to
transfer to other editors. Few plugins, no plugin manager, and every external
tool optional.

## Principles

**Prefer the built-in.** Neovim 0.12 ships a plugin manager, a completion
engine, a statusline, colorschemes and an LSP client. Each one used here is a
plugin not installed, a lockfile entry not pinned, and an upgrade that cannot
break.

**Small, finished dependencies.** A plugin that has not changed in a year is
usually done, not abandoned. Preferred over a larger one that changes weekly,
even when the larger one is more popular.

**Few dependencies, not a sparse interface.** The aim is less to install, not
less on screen. Breadcrumbs, a mode-coloured statusline, diagnostics written
out where you ask for them, fuzzy completion and bordered floats are all here — from options
Neovim already has, not from plugins that draw them.

**Every external tool is optional.** Clone this onto a bare server and it
works: bindings fall back to built-ins, and `:checkhealth config` says what is
missing and what that costs. That includes fonts — symbols stay within plain
UTF-8, so nothing needs a patched Nerd Font.

**Bindings should transfer.** Muscle memory is expensive to build, so it is
spent on keys that also work in Helix, Zed, VS Code and RubyMine — not on keys
that only work here.

**Stable and simple over complete.** Our own code follows the same rule as the
plugins: the standard way first — Neovim's, git's, a plugin's documented
options — and our own only when that cannot do it. A feature earns its code by
being used often; a rare one is left to the tool that already has it, or left
out. When a rare case and a simple design conflict, the simple design wins:
what breaks quietly costs more than what is missing.

## Keys

The whole scheme is one sentence:

> `g` jumps · `gr` acts on symbols · `<leader>` opens tools · `[`/`]` iterate
> lists · `<C-w>` windows

### Why these keys

**`gd` `gD` `gy` `gI` for navigation.** Neovim 0.12 provides `gri` and `grt`
for two of these, but `gd`/`gy`/`gI` is what Helix, LazyVim, AstroNvim and Zed
use, and IdeaVim ships `gd` natively. Vim's own `gd` already meant "goto local
declaration", so the LSP version deepens an existing meaning rather than
replacing one.

**`gr*` for actions, kept exactly as Neovim defines it.** `grn` rename, `gra`
code action, `grr` references, `grx` codelens. The prefix has no mnemonic — it
won by elimination when `cr` and `gl` were rejected — but the suffixes are
plain, and these work in any stock Neovim you SSH into. They are relabelled
here, not remapped: core describes them as `vim.lsp.buf.rename()`, which is
accurate and unreadable.

**`[` and `]` follow tpope's rule**, which Neovim 0.12 adopted into core:
*"`[` always comes before `]`"*. Lowercase steps, uppercase jumps to the first
or last. `]d` diagnostics, `]q` quickfix, `]c` changes.

**`<leader>` is namespaced by domain, not by plugin**: `<leader>g` is git
whether gitsigns or something else provides it. Plugin-keyed namespaces break
when the plugin is replaced.

**`<leader>o` is reserved.** Nothing from any convention may claim it, so
personal bindings never collide with a future default. Borrowed from Spacemacs,
which is also where `<Space>` as leader comes from — chosen there for the
thumb, to avoid modifier strain.

Help comes in layers. which-key lists what can follow a prefix, with the
mnemonic letter bracketed. `<leader>?` shows the cheatsheet in a float: a real
help file, so `K` on any key in it opens that key's help page, `<C-]>` follows
a link, and `<leader>fh` finds its sections next to every other help file.
`:checkhealth config` reports conflicts and missing tools; `:KeymapAudit`
explains a conflict in detail.

## Plugins

`lua/plugins.lua` is the list, and says when each one loads. Each does one
thing:

| | |
|---|---|
| `nvim-lspconfig` | server definitions only, never `require`d |
| `nvim-treesitter` | compiles parsers; Neovim does the parsing |
| `gitsigns` | hunk signs, navigation, staging |
| `fzf-lua` | wraps the `fzf` binary; no build step, no dependencies |
| `mini.files` | file browser as an editable buffer |
| `which-key` | shows what a prefix contains |

Two are local rather than installed, both display layers over markdown that
leave the file alone:

- `lua/mdtable` aligns tables nobody padded — on screen by default, in the
  buffer on `,t`.
- `lua/mdheading` tints heading lines by depth, so the visual weight stops
  running backwards from the semantic one. The colour is derived from the
  current scheme.

Neither has dependencies or an opinion about filetypes: `init.lua` passes the
list in. Each has its own `README.md` and `DESIGN.md`.

    nvim -l lua/mdtable/test.lua      # their tests, no framework needed
    nvim -l lua/mdheading/test.lua
    nvim -l lua/setup/review_test.lua # review mode's, against a repository it builds
    nvim -l lua/setup/folds_test.lua  # zS, on nested folds it builds
    nvim -l lua/setup/training_test.lua # training mode, there and back
    nvim -l lua/setup/conceal_test.lua # conceal, hidden to read and shown to work on
    nvim -l lua/config/health_test.lua # :checkhealth config, failing on any error

### Not installed, and why

**No plugin manager.** `vim.pack` is built in and writes a committed lockfile.
It has no lazy-loading, which at this size costs nothing you can feel.

**No completion plugin.** `'completeopt'` plus `vim.lsp.completion` give fuzzy
matching, snippets and auto-imports. The menu is asked for rather than
volunteered — `<C-Space>` as in VS Code and Zed, or Vim's `<C-n>` — and `<C-y>`
accepts, as it has since Vim.

**No `mason`.** It installs a second, untracked, editor-only copy of tools the
system already manages, and Shopify warns against using it for `ruby-lsp`.
Servers come from `uv`, `brew` and `gem`, so shell, CI and editor share one binary.

**No statusline, winbar or colorscheme plugin.** The bundled colorscheme is used
as is. `setup/statusline.lua` builds on Neovim's default line — already carrying
diagnostic counts — adding a mode block, the git branch and repository state,
hunk counts, and the attached servers with what they are busy on. `setup/winbar.lua` draws
breadcrumbs from the language server's symbol tree. Both colour themselves from
groups the colorscheme defines, so they follow it when it changes.

**No `netrw`.** Deprecated upstream, and until 0.12.6 it carried a path that
executes code from `.netrwhist`. Disabled; `mini.files` replaces it.

**No formatter or linter plugin.** `gq` formats through the LSP because 0.12
sets `'formatexpr'`. Ruff and RuboCop already publish diagnostics.

## Layout

```
init.lua              load order
lua/options.lua       editor behaviour
lua/plugins.lua       what loads, and when
lua/keymaps.lua       every binding, as data
lua/setup/*.lua       per-feature configuration
lua/config/health.lua :checkhealth config, and the plugin surface the config uses
lua/**/*test.lua      tests, each run with nvim -l (see Plugins, below)
lua/mdtable/          local plugin: markdown tables, with its own README + DESIGN
lua/mdheading/        local plugin: markdown heading depth, likewise
doc/cheatsheet.txt    key reference, as help: <leader>? or :help cheatsheet
doc/config.txt        :help for what the config adds (:help config.txt)
docs/                 why it is built this way
```

Three questions, three answers: *what are my keys* is `keymaps.lua`, *what am I
running* is `plugins.lua`, *how does it behave* is `options.lua` plus `setup/`.

Keymaps are **data, not calls**. Each entry carries an optional `needs` and
`fallback`:

```lua
{ "<leader>ff", function() require("setup.fzf").files() end,
  desc = "Files", needs = "fzf", fallback = ":find " },
```

One loop in `setup/keymaps.lua` applies them, substituting the fallback when a
requirement is absent and reporting anything it had to skip. That is what makes
the config portable, and it keeps every binding in one readable file.

## Language support

| | server | installed with |
|---|---|---|
| Python | `basedpyright` + `ruff` | `uv tool install` |
| Ruby | `ruby-lsp` | `gem install`, into any Ruby ≥ 3 |
| Lua | `lua_ls` | `brew` |

`basedpyright` bundles its own Node, so projects pinning different Node
versions cannot disturb it. Virtualenvs are detected per project — `VIRTUAL_ENV`,
then `CONDA_PREFIX`, then `.venv` — with no plugin.

Ruby needs one trick. `ruby-lsp` requires Ruby ≥ 3 but does not have to *be* the
project's Ruby, so a legacy codebase is analysed by a modern server: the newest
rbenv Ruby with `ruby-lsp` installed. Where the Gemfile pins an old Ruby, Bundler
refuses to compose a bundle, so `ruby-lsp/Gemfile` here is used instead — the
project's code is indexed, its gems are not. RuboCop still runs through `:make`
with the project's own gem and `.rubocop.yml`. Ruby 3 projects need none of this.

## Setting up elsewhere

Clone and start Neovim; plugins install on first run. Then, for full function:

```sh
brew install fzf ripgrep fd tree-sitter-cli lua-language-server
uv tool install ruff
uv tool install basedpyright
RBENV_VERSION=3.x gem install ruby-lsp   # any Ruby >= 3; the newest is used
```

`:checkhealth config` reports what is present and what each gap costs.

After pulling, start Neovim: it installs plugins new to the lockfile, and adds
back to it any the config dropped that are still on disk. Then, as
`:help vim.pack` describes:

```vim
:lua vim.pack.update(nil, { target = 'lockfile' })   " :w applies, :q cancels
:lua vim.pack.del({ 'name' })   " each plugin `git diff nvim-pack-lock.json` adds back
:restart
```

The lockfile then matches the repo again. Moving nvim-treesitter rebuilds the
parsers.

## Plain Vim

`../vim/.vimrc` (the `vim` module) is this scheme's built-in subset for a box
with only Vim: leader, the find, git, toggle, lists and own namespaces, windows
and folds, no plugins and no network. Kept in sync by hand when a key moves in
`lua/keymaps.lua`; its header lists what it mirrors.

## Further reading

`docs/` holds the notes behind these choices: what the ecosystem converged on,
the churn and size measurements, and the awkward cases — netrw's code-injection
path, a Ruby 2.7 codebase. Useful when a decision here looks arbitrary.
