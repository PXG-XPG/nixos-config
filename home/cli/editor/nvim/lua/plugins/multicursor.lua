-- Multicursor mappings (Neovim 0.13+).
--
-- Neovim 0.13 has built-in multicursor support: extra cursors can be placed
-- in a buffer and every action is replayed at each of them. See
-- :help multicursor.
--
-- The built-in commands are used as they are; only the ones that are
-- awkward to reach are given a <leader> prefix here.
--
-- Note: the multicursor cursors are drawn as real terminal cursors when the
-- terminal supports the kitty multiple-cursors protocol (kitty does), and as
-- hl-MCursor highlights otherwise.

local map = vim.keymap.set

-- The namespace that holds the multicursor positions.
local mc_ns = vim.api.nvim_create_namespace("nvim.multicursor")

-- Remove all multicursors of the current buffer.
local function mc_clear()
  vim.api.nvim_buf_clear_namespace(0, mc_ns, 0, -1)
end

-- <leader>vc  Clear the multicursors (same as CTRL-L, but only this part).
map("n", "<leader>vc", mc_clear, { desc = "Clear multicursors" })

-- <leader>vq  Toggle the multicursors at the cursor (the built-in Q).
map("n", "<leader>vq", "Q", { desc = "Toggle multicursor at cursor" })

-- <leader>vu  Restore the multicursors of the last session (the built-in gQ).
map("n", "<leader>vu", "gQ", { desc = "Restore multicursors" })

-- <leader>vz  Place a cursor at every word (the built-in zqw).
map("n", "<leader>vz", "zqw", { desc = "Multicursor on every word" })

-- <leader>va  Insert an ascending number at every cursor (the built-in
-- g CTRL-A). The number is inserted at the cursor position, so it is only
-- useful when the cursor is at the place where the number belongs (for
-- example at the start of the line, see <leader>vl below).
map("n", "<leader>va", "g<C-a>", { desc = "Number the multicursors" })

-- <leader>vl  Place a cursor on every line of the selection (the built-in
-- v_Q). It needs a Visual selection, so it is bound in Visual mode too.
map("x", "<leader>vl", "Q", { desc = "Multicursor on every selected line" })

-- <leader>vL  Place a cursor at the start of every line of the buffer and
-- number them: this is the combination to use when a list of items has to
-- be filled in (1foo, 2foo, 3foo, ...).
--
-- The keys are fed instead of run with :normal, because :normal does not
-- trigger the multicursor cascade.
map("n", "<leader>vL", function()
  local keys = vim.api.nvim_replace_termcodes("zqj", true, false, true)
  vim.api.nvim_feedkeys(keys, "x", false)
  keys = vim.api.nvim_replace_termcodes("g<C-a>", true, false, true)
  vim.api.nvim_feedkeys(keys, "x", false)
end, { desc = "Number every line of the buffer" })

-- <leader>vn  Place a cursor at every match of the pattern under the cursor.
-- zqgn needs the last search pattern, so it is set first. The previous
-- search pattern is restored afterwards.
map("n", "<leader>vn", function()
  local pattern = vim.fn.expand("<cword>")
  if pattern == "" then
    vim.notify("No word under the cursor", vim.log.levels.WARN)
    return
  end
  local saved = vim.fn.getreg("/")
  vim.fn.setreg("/", pattern)
  vim.cmd("normal! zqgn")
  -- Restore the previous search pattern.
  vim.fn.setreg("/", saved)
end, { desc = "Multicursor on every match of the word" })

-- <leader>vs  Toggle the follow mode (the built-in q=): the cursor relative
-- motions are replayed at every cursor.
map("n", "<leader>vs", "q=", { desc = "Toggle multicursor follow mode" })

-- Note: no notification on CmdAtom here. CmdAtom is the event that the
-- multicursor implementation itself uses to replay the actions at every
-- cursor, and a user autocommand on it interferes with the cascade (the
-- multicursors are then not placed at all).
