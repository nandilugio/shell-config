-- Tests for setup/conceal.lua:  nvim -l lua/setup/conceal_test.lua
--
-- No framework; exit code is 0 when all pass. -l loads the real config, so the
-- autocommands are the ones in use. Visual and Select mode are entered for
-- real. Insert mode can't be held under `nvim -l`, as feedkeys leaves it on
-- returning, so there update() is called with mode() stubbed: one step short
-- of the keystroke.

local passed, failed = 0, 0

local function check(name, got, want)
  if vim.deep_equal(got, want) then
    passed = passed + 1
  else
    failed = failed + 1
    io.write(("FAIL  %s\n        got:  %s\n        want: %s\n"):format(name, vim.inspect(got), vim.inspect(want)))
  end
end

if not package.loaded["setup.keymaps"] then dofile(vim.fn.stdpath("config") .. "/init.lua") end

local conceal = require("setup.conceal")

local function press(keys) vim.api.nvim_feedkeys(vim.keycode(keys), "xt", false) end
local function level(win) return vim.wo[win or 0].conceallevel end

-- update() as it runs in `mode`, which stays in force until the next call.
local real_mode = vim.fn.mode
local function in_mode(mode)
  vim.fn.mode = function() return mode end
  conceal.update()
end

vim.cmd("silent! only! | enew!")
vim.api.nvim_buf_set_lines(0, 0, -1, false, { "one **two**", "three" })

-- ── Reading ─────────────────────────────────────────────────────────────────

check("hidden by default", vim.o.conceallevel, 2)
check("the cursor line too, in Normal mode only", vim.o.concealcursor, "n")

-- ── Selecting, for real ─────────────────────────────────────────────────────

for _, key in ipairs({ "v", "V", "<C-v>", "gh" }) do
  press(key)
  check(key .. " shows the source", level(), 0)
  press("<Esc>")
  check(key .. " and <Esc> hides it again", level(), 2)
end

-- ── Inserting, with mode() stubbed ──────────────────────────────────────────

in_mode("i")
check("insert shows the source", level(), 0)
-- What the window gives its next buffer is not the level it has meanwhile.
check("the window's own default is left alone", vim.api.nvim_get_option_value("conceallevel", { scope = "global" }), 2)
in_mode("niI")
check("a command run from insert with <C-o> keeps showing it", level(), 0)
in_mode("i")
check("and back in insert", level(), 0)
in_mode("n")
check("leaving insert hides it again", level(), 2)

for _, mode in ipairs({ "no", "R", "c" }) do
  in_mode(mode)
  check(("mode %s stays hidden"):format(mode), level(), 2)
end
in_mode("n")

-- ── Turned off with <leader>uc ──────────────────────────────────────────────

vim.o.conceallevel = 0
in_mode("i")
in_mode("n")
check("off stays off after inserting", level(), 0)
vim.o.conceallevel = 2

-- ── A window left while inserting ───────────────────────────────────────────

-- The split is a copy of a window already showing the source: its level to
-- return to is not the 0 it was born with.
local first = vim.api.nvim_get_current_win()
in_mode("i")
vim.cmd("split") -- WinEnter, still in insert mode
local second = vim.api.nvim_get_current_win()
check("a window split off shows the source", level(second), 0)
check("the one left still does", level(first), 0)
in_mode("n")
check("both get their level back", { level(first), level(second) }, { 2, 2 })

-- One that was there already, and turned off, stays off.
vim.o.conceallevel = 0 -- the second window
vim.api.nvim_set_current_win(first)
in_mode("i")
vim.api.nvim_set_current_win(second) -- WinEnter, still in insert mode
in_mode("n")
check("a window entered keeps its own level", { level(first), level(second) }, { 2, 0 })

vim.fn.mode = real_mode

-- ── Whole lines stay ────────────────────────────────────────────────────────
-- Markdown's queries hide a code block's fence lines altogether. Asked of the
-- query as the highlighter asks it: no capture may still carry conceal_lines.

local function hides_lines(buf)
  local tree = vim.treesitter.get_parser(buf, "markdown"):parse()[1]
  local query = vim.treesitter.query.get("markdown", "highlights")
  for id, _, meta in query:iter_captures(tree:root(), buf) do
    if meta.conceal_lines or meta[id] and meta[id].conceal_lines then return true end
  end
  return false
end

local ok, added = pcall(vim.treesitter.language.add, "markdown")
if not (ok and added) then
  io.write("SKIP  whole lines stay: no markdown parser\n")
else
  vim.cmd("silent! only! | enew!")
  vim.api.nvim_buf_set_lines(0, 0, -1, false, { "text", "", "```lua", "print(1)", "```", "", "more" })
  vim.bo.filetype = "markdown"
  check("a code block's fence lines are not hidden", hides_lines(0), false)
end

io.write(("%d passed, %d failed\n"):format(passed, failed))
os.exit(failed == 0 and 0 or 1)
