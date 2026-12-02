vim.pack.add({
  {
    src = "https://github.com/ibhagwan/fzf-lua",
    version = "a306c293b37b",
  },
})

local fzf = require("fzf-lua")

fzf.setup({
  "default-title",
  files = {
    fd_opts = "--color=never --type f --hidden --follow --exclude .git",
  },
  grep = {
    rg_opts = "--column --line-number --no-heading --color=always --smart-case --max-columns=4096 -g '!*.min.*'",
  },
  keymap = {
    builtin = {
      -- [1] = true: keep fzf-lua's default keymaps (the bind table is a
      -- special case: without this line it would be replaced entirely)
      true,
      -- Move the cursor into the preview window: after that the usual nvim
      -- keys work there (ctrl-d/u/f/b), as well as searching (/ n) and
      -- jumping (gg G).
      -- The default <S-down>/<M-S-down> cannot be sent by the terminal
      -- (terminals do not send the escape sequences for Shift+arrow keys).
      ["<C-p>"] = "focus-preview",
    },
  },
})

-- Image preview: image.nvim draws the picture inside the fzf-lua preview
-- floating window (a real nvim window).
--
-- fzf-lua's default previewer is "builtin", which renders the content into a
-- real nvim floating window (fzf's own preview area is hidden so that the
-- nvim window shows through). fzf-lua leaves the attach_snacks_image_buf hook
-- there for snacks.image; we use image.nvim instead, because image.nvim has
-- already been verified to work in kitty / wezterm (the markdown image popup).
--
-- Note: do not go down the road of fzf's --preview with chafa/sixel - that
-- means "the fzf process writes graphics escape sequences to the terminal",
-- and fzf's support for the kitty graphics protocol is experimental and does
-- not work in practice.
local builtin = require("fzf-lua.previewer.builtin")

-- image.nvim is loaded after this file (alphabetical order), so it has to be
-- required lazily
local preview_image = nil -- the image instance that is currently shown

-- Clear the image that is currently shown.
-- The terminal's graphics layer (the kitty protocol) does not disappear when
-- the text is redrawn, so when switching from an image to another file it has
-- to be cleared explicitly, otherwise the image stays in the preview window
-- and overlaps the text.
local function clear_preview_image()
  if not preview_image then
    return
  end
  local img = preview_image
  preview_image = nil
  pcall(function()
    img:clear()
  end)
end

-- 1) Clear the previous image whenever the previewed entry changes.
--    populate_preview_buf is the entry point for rendering the preview and it
--    runs before the branches that return early (cache hit, buffer already
--    loaded, location, ...), so clearing here is the most reliable place.
local fzf_winid = nil -- fzf's terminal window (used to go back to the list
-- from the preview window)
local last_topline = nil -- the current first line of the preview window (used
-- to decide whether the scrollbar has to be updated)

local orig_populate = builtin.buffer_or_file.populate_preview_buf
builtin.buffer_or_file.populate_preview_buf = function(self, entry_str, ...)
  clear_preview_image()
  if self.win then
    fzf_winid = self.win.fzf_winid
  end
  last_topline = nil -- force one scrollbar update after the new content is
  -- rendered
  return orig_populate(self, entry_str, ...)
end

-- focus-preview moves the cursor into the preview window, so there has to be
-- a way to get back to the fzf list.
-- fzf-lua has no built-in focus-picker, so <Esc> is used to go back from the
-- preview window.
--
-- In addition, <C-h/j/k/l> are mapped globally to <C-w>h/j/k/l (window
-- navigation), but the preview is a floating window and <C-w>h would jump to
-- a normal window outside of the floating one -> the cursor would leave
-- fzf-lua entirely. So they are overridden to scroll inside the preview window
-- (this only affects the preview buffer, the global keymaps stay untouched).
local preview_scroll_maps = {
  ["<C-j>"] = "gj", -- next line
  ["<C-k>"] = "gk", -- previous line
  ["<C-h>"] = "zh", -- scroll left (only meaningful once wrap is off with F3)
  ["<C-l>"] = "zl", -- scroll right
}

local function set_preview_keymaps()
  local win = vim.api.nvim_get_current_win()
  local ok, is_preview = pcall(vim.api.nvim_win_get_var, win, "fzf_lua_preview")
  if not (ok and is_preview) then
    return
  end
  local buf = vim.api.nvim_get_current_buf()
  vim.keymap.set("n", "<Esc>", function()
    local target = fzf_winid
    if not (target and vim.api.nvim_win_is_valid(target)) then
      local w = require("fzf-lua.win").__SELF()
      target = w and w.fzf_winid or nil
    end
    if target and vim.api.nvim_win_is_valid(target) then
      vim.api.nvim_set_current_win(target)
      -- In the terminal buffer insert mode == terminal mode; without entering
      -- it the arrow keys are swallowed by nvim itself (the cursor runs around
      -- in the fzf window and only recovers after pressing i).
      vim.cmd("startinsert")
    else
      -- Fallback: once the only exit is locked down, do not trap the user.
      -- wincmd is an Ex command and is not affected by the <C-w> <Nop> mapping.
      vim.cmd("wincmd p")
    end
  end, { buffer = buf, silent = true, nowait = true })
  for lhs, rhs in pairs(preview_scroll_maps) do
    vim.keymap.set("n", lhs, rhs, { buffer = buf, silent = true, nowait = true })
  end
  -- Lock down the exits: the preview window can only be left with <Esc>.
  --  <C-w> is the prefix of all window commands (<C-w>w/h/c/q ...); disabling
  --        it prevents accidentally jumping out and also avoids <C-w>c closing
  --        the preview floating window, which would invalidate fzf-lua's
  --        preview_winid.
  --  ":"    is the same: :q / :close / :wincmd can all leave or close windows.
  --  Note that these are buffer local mappings only, <C-w> in a normal buffer
  --  is not affected at all.
  vim.keymap.set("n", "<C-w>", "<Nop>", { buffer = buf, silent = true, nowait = true })
  vim.keymap.set("n", ":", "<Nop>", { buffer = buf, silent = true, nowait = true })
  -- Disable q as well: otherwise, once ":" is swallowed by <Nop>, typing ":q"
  -- starts recording a macro (waiting for a register), which is confusing.
  vim.keymap.set("n", "q", "<Nop>", { buffer = buf, silent = true, nowait = true })
end

-- WinEnter: when switching windows; BufWinEnter: when changing the buffer
-- inside a window (both have to be covered)
vim.api.nvim_create_autocmd({ "WinEnter", "BufWinEnter" }, {
  callback = set_preview_keymaps,
})

-- When the preview is scrolled with the usual nvim keys, fzf-lua does not
-- know where it scrolled to -> the scrollbar does not follow.
-- The scrollbar is drawn by fzf-lua in a separate floating window
-- (win/scrollbar.lua) and is computed from the window's topline, so this
-- listens for scrolling and cursor movement and calls
-- update_preview_scrollbar() explicitly.
local scrollbar_timer = nil

vim.api.nvim_create_autocmd({ "WinScrolled", "CursorMoved" }, {
  callback = function(args)
    local self_ = require("fzf-lua.win").__SELF()
    if not self_ or not self_.preview_winid or not vim.api.nvim_win_is_valid(self_.preview_winid) then
      return
    end
    -- <amatch> is the window id for WinScrolled and <abuf> for CursorMoved
    local is_preview = (args.match and tonumber(args.match) == self_.preview_winid)
      or args.buf == vim.api.nvim_win_get_buf(self_.preview_winid)
    if not is_preview then
      return
    end
    if scrollbar_timer then
      return
    end
    scrollbar_timer = vim.defer_fn(function()
      scrollbar_timer = nil
      local topline = vim.fn.line("w0", self_.preview_winid)
      if topline == last_topline then
        return
      end
      last_topline = topline
      pcall(function()
        self_:update_preview_scrollbar()
      end)
    end, 30)
  end,
})

-- 2) Clear the image when the picker is closed, otherwise a ghost image is
-- left on the screen
local orig_close = builtin.buffer_or_file.close
builtin.buffer_or_file.close = function(self, ...)
  clear_preview_image()
  return orig_close(self, ...)
end

-- 3) The image itself: take over the hook that fzf-lua reserves for
-- snacks.image
builtin.buffer_or_file.attach_snacks_image_buf = function(self, buf, entry)
  local path = entry and entry.path
  if not path then
    return false
  end

  local ok_magic, magic = pcall(require, "image/utils/magic")
  if not ok_magic or not magic.is_image(path) then
    return false
  end

  local win = self.win and self.win.preview_winid
  if not win or not vim.api.nvim_win_is_valid(win) then
    return false
  end

  local ok, img = pcall(function()
    return require("image").from_file(path, {
      buffer = buf,
      window = win,
      x = 0,
      y = 0,
      -- fill the whole preview window (the global config only uses 50% of
      -- the height by default)
      max_width_window_percentage = 100,
      max_height_window_percentage = 100,
    })
  end)
  if not ok or not img then
    return false
  end
  preview_image = img

  -- keep it consistent with fzf-lua's snacks branch
  entry.do_not_cache = true
  entry.no_scrollbar = true
  self.clear_on_redraw = true
  self:set_preview_buf(buf, true)

  -- render only after the buffer is shown, otherwise the position is wrong
  vim.schedule(function()
    if preview_image == img and vim.api.nvim_win_is_valid(win) then
      pcall(function()
        img:render()
      end)
    end
  end)
  return true
end

vim.keymap.set("n", "<leader>ff", function()
  fzf.files()
end, { desc = "Find files" })

vim.keymap.set("n", "<leader>fg", function()
  fzf.live_grep()
end, { desc = "Live grep" })

vim.keymap.set("n", "<leader>fb", function()
  fzf.buffers()
end, { desc = "Find buffers" })

vim.keymap.set("n", "<leader>fr", function()
  fzf.oldfiles()
end, { desc = "Recent files" })

vim.keymap.set("n", "<leader>fh", function()
  fzf.help_tags()
end, { desc = "Help tags" })
