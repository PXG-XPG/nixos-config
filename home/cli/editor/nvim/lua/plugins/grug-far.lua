vim.pack.add({
  { src = "https://github.com/MagicDuck/grug-far.nvim", version = "1.6.79" },
})

require("grug-far").setup({})

-- Open grug-far (the whole project)
vim.keymap.set({ "n", "x" }, "<leader>sr", function()
  require("grug-far").open()
end, { desc = "Search & replace (project)" })

-- Prefill the search with the word under the cursor
vim.keymap.set("n", "<leader>sw", function()
  require("grug-far").open({ prefills = { search = vim.fn.expand("<cword>") } })
end, { desc = "Search & replace word under cursor" })

-- Replace only within the current file
vim.keymap.set("n", "<leader>sf", function()
  require("grug-far").open({ prefills = { paths = vim.fn.expand("%") } })
end, { desc = "Search & replace in current file" })

-- Visual selection: prefill the search and restrict the path to the current
-- file
vim.keymap.set("x", "<leader>sF", function()
  require("grug-far").with_visual_selection({ prefills = { paths = vim.fn.expand("%") } })
end, { desc = "Search & replace selection in current file" })
