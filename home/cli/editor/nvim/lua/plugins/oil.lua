vim.pack.add({ "https://github.com/stevearc/oil.nvim" })

require("oil").setup({
  view_options = { show_hidden = true },
  float = {
    padding = 2,
    max_width = 0.6,
    max_height = 0.6,
    border = "rounded",
  },
  -- keep oil's default keymaps inside the buffer (<CR> to enter, - to go up,
  -- <C-s/h/t> to split, ...)
})

-- The global entry keymap
vim.keymap.set("n", "<leader>e", function()
  require("oil").open_float()
end, { desc = "Oil: toggle file manager (float)" })

vim.keymap.set("n", "<leader>E", function()
  require("oil").open(vim.fn.getcwd())
end, { desc = "Oil: open cwd" })
