-- Options, and the few mappings and autocommands that belong to an option
-- rather than to the keymap scheme. Every other binding is in keymaps.lua.

-- Before any mapping: Vim captures the leader at definition time.
vim.g.mapleader = " "
vim.g.maplocalleader = ","

-- netrw is deprecated and being dismantled upstream; it also shipped a
-- code-execution path via .netrwhist (GHSA-crm5-rh6j-2c7c, patched only in
-- 0.12.6). mini.files replaces it.
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- Neovim can host plugins written in these languages through "providers",
-- and looks for their host packages (pynvim, the neovim gem...) when asked.
-- Everything here is Lua, so it is told not to look: no :python3, no
-- :checkhealth warnings for packages nothing uses.
vim.g.loaded_python3_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_node_provider = 0
vim.g.loaded_perl_provider = 0

-- Timing
vim.o.updatetime = 250
vim.o.timeoutlen = 300

-- Search
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.inccommand = "split" -- live preview for :s

-- Editing
vim.o.clipboard = "unnamedplus"
vim.o.mouse = "a"
vim.o.confirm = true -- ask instead of failing on unsaved changes
vim.o.virtualedit = "block"
-- Indentation: the default, under each language's ftplugin and a project's
-- .editorconfig; <leader>oi changes it for a buffer. 'softtabstop' follows
-- 'shiftwidth', so Backspace removes what >> adds. A real tab shows 8 wide,
-- as git, less and GitHub draw it (:help 'tabstop').
vim.o.expandtab = true
vim.o.shiftwidth = 2
vim.o.softtabstop = -1
vim.o.tabstop = 8
vim.o.fixendofline = false -- do not silently add a trailing newline
-- 'whichwrap' is set by setup/training.lua, with the arrows it is about.

-- Appearance
vim.o.number = true
vim.o.scrolloff = 10
vim.o.signcolumn = "yes"
vim.o.cursorline = true
vim.o.breakindent = true
vim.o.linebreak = true -- wrap at word boundaries ('breakat'), not mid-word
vim.o.showbreak = "↪ "
vim.o.showmode = false -- the statusline has a mode block
vim.o.list = true
vim.opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
-- Hide what a language's highlighting marks as concealable (markdown's
-- emphasis markers, link targets and code fences; JSON's quotes): text reads
-- as it renders. The cursor line hides too while reading, and shows its source
-- while inserting, selecting or on the command line. <leader>uc toggles.
vim.o.conceallevel = 2
vim.o.concealcursor = "n"

-- One border for every float. Without one the text runs into the buffer
-- behind it and reads as corruption. Hover, signature help, diagnostics,
-- gitsigns' previews and mini.files all read this; fzf-lua and the cheatsheet
-- draw the same square one themselves. which-key opts out (setup/keymaps.lua).
vim.o.winborder = "single"

-- Yanking is the one edit that leaves no trace in the buffer, so nothing else
-- confirms that `yap` took the paragraph you meant.
vim.api.nvim_create_autocmd("TextYankPost", {
  desc = "Highlight yanked text",
  callback = function() vim.hl.on_yank() end,
})

-- Splits open where the eye expects them
vim.o.splitright = true
vim.o.splitbelow = true

-- Completion is native in 0.12, so no plugin.
--
-- Asked for, never volunteered: a menu that appears while you are still
-- thinking interrupts more than it helps. Off is also Vim's and Neovim's own
-- default. The trigger is Vim's: <C-n>/<C-p> walk 'complete', <C-x><C-o> asks
-- the language server alone — no mapping needed, and they work in any vi.
--
-- Costs nothing: autotrigger off only skips an InsertCharPre autocommand, so
-- snippets and auto-imports still arrive through those keys.
--
-- In 'complete', "o" is 'omnifunc', which the LSP client sets on attach —
-- without it the menu never reaches the server. "noselect" means the first
-- candidate is never inserted on your behalf.
vim.o.autocomplete = false
vim.o.complete = ".,w,b,u,o"
vim.o.completeopt = "menu,menuone,popup,noselect,fuzzy"

-- Other editors' completion keys, <C-Space> to open the menu and Enter to
-- accept, are setup/training.lua's: its compat preset has them, training mode
-- hints at <C-n> and <C-y> instead.

-- Esc with the menu open would keep what is selected, turning a glance at the
-- list into an edit you did not ask for. <C-e> restores what you typed; a
-- second Esc leaves insert. With nothing selected, Esc behaves as it always has.
vim.keymap.set("i", "<Esc>", function()
  return vim.fn.complete_info({ "selected" }).selected ~= -1 and "<C-e>" or "<Esc>"
end, { expr = true, desc = "Dismiss completion, else leave insert mode" })

-- Folds via treesitter, all open on entry.
vim.o.foldmethod = "expr"
vim.o.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.o.foldlevel = 99
-- A closed fold shows its first line as is, syntax colours included, instead
-- of a grey "+-- N lines: ..." summary: closing folds leaves an outline.
vim.o.foldtext = ""

-- Same terms as insert mode, with <Tab> as the trigger (Vim's default, and
-- every shell's). Popup rather than a line of matches, and fuzzy, so :e cfg
-- finds config. "lastused" sorts buffers by recency. Once open, the keys are
-- insert mode's: <C-n>/<C-p>, <C-y>, <C-e>.
vim.o.wildmode = "full:lastused"
vim.o.wildoptions = "pum,fuzzy,tagfile"

-- Keep <Up>/<Down> on history; the menu is <C-n>/<C-p> and <Tab>.
for _, key in ipairs({ "<Up>", "<Down>" }) do
  vim.keymap.set("c", key, function()
    return vim.fn.wildmenumode() == 1 and ("<C-E>" .. key) or key
  end, { expr = true, desc = "Command history" })
end

-- Recursive 'path' so :find works as a fallback where fzf is absent.
vim.o.path = vim.o.path .. ",**"

-- Both fill the quickfix list, which ]q / [q navigate.
if vim.fn.executable("rg") == 1 then
  vim.o.grepprg = "rg --vimgrep --smart-case"
  vim.o.grepformat = "%f:%l:%c:%m"
end

-- Swap and undo files are Neovim's defaults, on purpose: a
-- swap file recovers a crash, and 'undofile' stays off, since it would keep
-- every edited file's history, deleted text included, indefinitely.

-- Bundled with Neovim: no plugin, no churn.
vim.cmd.colorscheme("default")
