-- Keep fcitx5 in sync with the Neovim mode.
--
-- Problem: the state of the fcitx5 input method is global, while the
-- Neovim mode is per-buffer/per-window. When fcitx5 is in Chinese mode it
-- swallows the keys that are used for navigation (h, j, k, l, ...), so they
-- never reach Neovim and the cursor does not move. The two sides have no way
-- of talking to each other, so the input method has to be switched back
-- manually.
--
-- Solution: switch the input method on every mode change.
--   - Insert mode: restore the input method that was active when Insert
--     mode was left (Chinese stays Chinese, English stays English).
--   - Every other mode (Normal, Visual, Select, command line, ...): switch
--     to the English keyboard layout, so that all the normal mode keys work
--     immediately.
--
-- The input method is switched by name ("keyboard-us" / "pinyin") and not
-- by the on/off switch of "fcitx5-remote -c" / "-o", because only the name
-- allows remembering which input method was active.
--
-- The names depend on the fcitx5 configuration; check them with:
--   fcitx5-remote -n
--
-- Known limitation: the input method is only synced on a mode change. If the
-- input method is switched to Chinese by hand while already in Normal or
-- Visual mode, no mode change happens, so nothing is synced and the keys are
-- still swallowed by the input method. Switching the mode (e.g. pressing
-- <Esc> and then "i" again) or switching the input method back to English
-- fixes it.
--
-- This cannot be detected from Neovim:
--   - fcitx5 has no signal for "the input method changed"; its D-Bus
--     controller only offers the methods Activate / Deactivate /
--     SetCurrentIM, which are calls, not notifications.
--   - The swallowed keys never reach Neovim, so no event is emitted for them
--     either (CmdAtom is only triggered for keys that were processed).
-- The only event that keeps firing is SafeState, but polling it costs about
-- 3 ms per query (a fork + exec of fcitx5-remote) and it fires roughly 60
-- times per second while idle, which would burn a fifth of a CPU core
-- continuously.
--
-- The proper solution would be an "IME inhibitor" in the terminal emulator:
-- the escape sequence CSI ? 737769 h / l enables and disables the IME.
-- foot supports it, and kitty has added it for the upcoming 1.0.0 release
-- (the private mode 737769, with 8441 as the RLogin alias). kitty 0.51.1,
-- which is what is packaged in nixpkgs at the moment, does not support it
-- yet, so the escape sequence cannot be used here.
--
-- The community plugins (im-select.nvim, fcitx5.nvim) have the same
-- limitation, they all listen to the same set of mode events.

-- The input method used for everything that is not Insert mode.
local im_english = "keyboard-us"

-- Mode codes (as in v:event.old_mode / v:event.new_mode) that are
-- Insert-like: text is entered, so the input method should be kept.
local insert_modes = {
  i = true,
  ic = true,
  ix = true,
  R = true,
  Rc = true,
  Rx = true,
  Rvc = true,
  Rvx = true,
}

local function is_insert_mode(mode)
  return insert_modes[mode] == true
end

-- Run fcitx5-remote and return its output, trimmed.
-- Returns nil when fcitx5 is not available or not running.
local function fcitx5_remote(...)
  if vim.fn.executable("fcitx5-remote") ~= 1 then
    return nil
  end
  local cmd = { "fcitx5-remote", ... }
  local ok, out = pcall(vim.fn.system, cmd)
  if not ok or vim.v.shell_error ~= 0 then
    return nil
  end
  out = vim.trim(out)
  if out == "" then
    return nil
  end
  return out
end

-- The name of the currently active input method, e.g. "pinyin".
local function query_im()
  return fcitx5_remote("-n")
end

-- Switch to the given input method by name.
local function switch_im(im)
  if im == nil or im == "" then
    return
  end
  fcitx5_remote("-s", im)
end

-- The input method to restore when Insert mode is entered again. It is set
-- when Insert mode is left, so that the input method that was in use there
-- is restored (Chinese stays Chinese, English stays English).
local remembered_im = nil

-- Switch to the English layout.
local function to_english()
  switch_im(im_english)
end

-- The modes that were active before the current mode change. ModeChanged
-- reports the modes as v:event.old_mode / v:event.new_mode; the values of
-- the event itself (ev.old_mode) are not set, so they are read from
-- v:event.
local function changed_from(old_mode, new_mode)
  -- Leaving Insert mode: remember the current input method (it may have
  -- been switched by hand while in Insert mode), then switch to English, so
  -- that the normal mode keys work right away.
  if is_insert_mode(old_mode) and not is_insert_mode(new_mode) then
    remembered_im = query_im()
    to_english()
    return
  end

  -- Entering Insert mode: restore the remembered input method.
  if is_insert_mode(new_mode) and not is_insert_mode(old_mode) then
    switch_im(remembered_im)
    return
  end

  -- Any other mode change (Normal -> Visual, Insert -> command line, ...):
  -- switch to English.
  to_english()
end

-- The augroup is created once and reused: creating it again with
-- clear = true would remove the autocommands that were already registered.
local augroup = vim.api.nvim_create_augroup("fcitx5_sync", { clear = true })

vim.api.nvim_create_autocmd("ModeChanged", {
  group = augroup,
  pattern = "*",
  callback = function()
    changed_from(vim.v.event.old_mode, vim.v.event.new_mode)
  end,
})

-- The command line (":" / "/") is not a mode change that ModeChanged reports
-- as an insert mode change, so it is handled separately: it is always
-- English.
vim.api.nvim_create_autocmd({ "CmdlineEnter", "CmdlineLeave" }, {
  group = augroup,
  callback = function()
    to_english()
  end,
})

-- At startup Neovim is in Normal mode, so the input method has to be
-- English, whatever it was before.
vim.api.nvim_create_autocmd("VimEnter", {
  group = augroup,
  callback = function()
    to_english()
  end,
})
