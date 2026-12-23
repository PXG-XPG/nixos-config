-- ui2: Neovim's built-in experimental redesign of the "message + command line
-- UI" (:help ui2).
--
-- Floating windows + buffers replace the classic cmdline/message grid:
--   - no more "Press ENTER" interruptions
--   - no delays caused by warnings such as W10 "Changing a readonly file"
--   - the cmdline is highlighted while typing a command
--   - the pager becomes a buffer + window (g< shows the full message at any
--     time)
--   - messages that exceed cmdheight are collapsed and show a [+x] spill
--     indicator
--   - cmdheight = 0 works better with ui2
--
-- A module path with the _core prefix means it is an internal API, so the
-- behaviour may change between versions; keep an eye on it when upgrading.
-- To disable it, delete this file (or change enable to disable:
-- enable({ enable = false })).
--
-- Nvim 0.13 moved several ui2 settings out of the Lua config and into the
-- 'messagesopt' option:
--   - msg.msg.timeout -> messagesopt "timeout"
--   - msg.cmd.height  -> messagesopt "maxheight"
--   - pager_char      -> messagesopt "pager"
-- Passing the old keys to ui2.enable() is a hard error since 0.13.

local ui2 = require("vim._core.ui2")

-- 'messagesopt' requires "history" plus either "hit-enter" or "wait".
-- With ui2 the legacy "Press ENTER" prompt is never triggered, so "wait:0"
-- is used instead (it also keeps the message flow non-blocking).
-- "maxheight" is the maximum height of the expanded cmdline as a percentage
-- of 'lines' (max 100); "timeout" is how long a message stays visible, in
-- milliseconds.
vim.opt.messagesopt = "wait:0,history:500,progress:c,maxheight:50,timeout:4000"

ui2.enable({
  enable = true,
  msg = {
    targets = "cmd",
    dialog = { height = 0.5 },
    msg = { height = 0.5 },
    pager = { height = 1 },
  },
})

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("ui2_window_opts", { clear = true }),
  pattern = { "cmd", "msg", "pager", "dialog" },
  callback = function(ev)
    for _, win in ipairs(vim.api.nvim_list_wins()) do
      if vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_buf(win) == ev.buf then
        local wo = vim.wo[win]
        wo.number = false
        wo.relativenumber = false
        wo.signcolumn = "no"
        wo.foldcolumn = "0"
        wo.wrap = true
        wo.linebreak = false
        wo.spell = false
      end
    end
  end,
})