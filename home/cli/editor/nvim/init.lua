vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Disable the built-in netrw (file browsing is handled by oil.nvim)
-- This has to be set before the plugins are loaded, otherwise netrw is
-- loaded first
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

require("options")
require("keymaps")
require("plugins")
require("packmgr")
