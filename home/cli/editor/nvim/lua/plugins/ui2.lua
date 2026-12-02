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
-- behaviour may change between versions (on master, cfg.pager_char and
-- cfg.msg.msg.timeout have been replaced by the "pager"/"timeout" options of
-- 'messagesopt'); keep an eye on it when upgrading.
-- To disable it, delete this file (or change enable to disable:
-- enable({ enable = false })).

local ui2 = require("vim._core.ui2")

ui2.enable({
  enable = true,
  msg = {
    targets = "cmd",
    cmd = { height = 0.5 },
    dialog = { height = 0.5 },
    msg = { height = 0.5, timeout = 4000 },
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