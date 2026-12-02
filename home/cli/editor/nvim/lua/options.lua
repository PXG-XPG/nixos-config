local opt = vim.opt

opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.signcolumn = "yes"
opt.termguicolors = true

opt.scrolloff = 8
opt.splitright = true
opt.splitbelow = true

opt.ignorecase = true
opt.smartcase = true

opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2

opt.undofile = true
opt.swapfile = false
opt.updatetime = 250

opt.timeoutlen = 300 -- how long to wait for a multi key sequence (including
-- <leader>); the smaller it is, the faster the which-key popup appears

opt.cmdheight = 0 -- ui2 experimental cmdline: 0 hides the cmdline and shows
-- it as a floating window when pressing :

opt.clipboard = "unnamedplus" -- wl-clipboard is already in PATH, injected by
-- the neovim wrapper

-- Folding (foldmethod is set to expr by treesitter for the languages it
-- supports)
opt.foldlevel = 99 -- start with everything expanded
opt.foldlevelstart = 99
opt.foldenable = true
opt.foldcolumn = "1"
