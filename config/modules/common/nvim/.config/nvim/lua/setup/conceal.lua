-- Conceal: text reads as it renders, and shows its source while worked on.
--
-- What a language's highlighting marks as concealable is hidden (markdown's
-- emphasis markers and link targets; JSON's quotes). <leader>uc toggles it
-- for a window. Whole lines are never hidden: see keep_lines().
--
-- 'concealcursor' can only bring back the cursor line, so the window does it:
-- in Insert, Visual and Select mode it shows everything, and gets its level
-- back afterwards. The same rule as the markdown layers (mdtable, mdheading),
-- so the reading view and the source switch as one.

local M = {}

vim.o.conceallevel = 2
-- Hidden on the cursor line too while reading. On the command line it shows:
-- with 'incsearch' that is the line a search lands on.
vim.o.concealcursor = "n"

-- A command run from insert with <C-o> ("niI") is still work on the text:
-- insert comes back by itself, and hiding for that one command would flash.
local function working()
  local mode = vim.fn.mode(1)
  return mode == "niI" or ("ivV\22sS\19"):find(mode:sub(1, 1), 1, true) ~= nil
end

-- Local to the window, as :setlocal: what the window gives its next buffer
-- stays as it was.
local function set(win, level)
  vim.api.nvim_set_option_value("conceallevel", level, { scope = "local", win = win })
end

-- The level to return to is kept on the window, w:conceal_reading. Every
-- window that has one gets it back, not just the current one: a window can be
-- left while still in insert mode.
--
-- `entered` is for a window entered while working. One split off just then is
-- a copy of a window already showing the source, so its 0 is not its reading
-- level: what it gives its next buffer, which the copy carries too, is.
function M.update(entered)
  if working() then
    if vim.w.conceal_reading == nil then
      local level = vim.wo.conceallevel
      if entered and level == 0 then
        level = vim.api.nvim_get_option_value("conceallevel", { scope = "global" })
      end
      vim.w.conceal_reading = level
      set(0, 0)
    end
    return
  end
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    local level = vim.w[win].conceal_reading
    if level then
      set(win, level)
      vim.w[win].conceal_reading = nil
    end
  end
end

local group = vim.api.nvim_create_augroup("conceal", { clear = true })

-- ModeChanged rather than InsertEnter and InsertLeave: none fires for
-- i_CTRL-C, and Visual has no such pair. WinEnter for a window entered while
-- still in insert mode.
vim.api.nvim_create_autocmd({ "ModeChanged", "WinEnter" }, {
  group = group,
  callback = function(ev) M.update(ev.event == "WinEnter") end,
})

-- A query can hide whole lines (conceal_lines: markdown's code fences). Then
-- every line below them moves when the source shows, and in the reading view
-- the cursor can sit on a line that isn't drawn, where dd deletes it unseen.
-- So those patterns are switched off, once per language, and such lines
-- always show. Found by what they do, not by number, so a query update can't
-- point this at another pattern.
local kept = {}
local function keep_lines(lang)
  if kept[lang] then return end
  kept[lang] = true
  local ok, query = pcall(vim.treesitter.query.get, lang, "highlights")
  if not ok or not query then return end
  for id, directives in pairs(query.info.patterns) do
    for _, directive in ipairs(directives) do
      if directive[1] == "set!" and directive[2] == "conceal_lines" then
        query.query:disable_pattern(id)
        break
      end
    end
  end
end

-- The highlighter reads the query at its first redraw, after this.
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  callback = function(ev)
    local lang = vim.treesitter.language.get_lang(ev.match)
    if lang then keep_lines(lang) end
  end,
})

return M
