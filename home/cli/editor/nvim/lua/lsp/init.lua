-- LSP entry point: installs nvim-lspconfig, loads the per language
-- configurations and registers the shared keymaps.
-- The per language configurations live in this directory, one file per
-- language. They are configured with vim.lsp.config() and then enabled by
-- this file (or by the file itself).

vim.pack.add({ "https://github.com/neovim/nvim-lspconfig" })

-- Discover the language configuration files in this directory automatically
-- (excluding init.lua) and load them in alphabetical order
local dir = vim.fn.stdpath("config") .. "/lua/lsp"
local names = {}
for name in vim.fs.dir(dir) do
  if name:sub(-4) == ".lua" and name ~= "init.lua" then
    names[#names + 1] = (name:gsub("%.lua$", ""))
  end
end
table.sort(names)

for _, name in ipairs(names) do
  require("lsp." .. name)
end

-- The keymaps that are attached to every language server
vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(args)
    local buf = args.buf
    local map = function(mode, lhs, rhs, desc)
      vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc })
    end

    map("n", "gd", vim.lsp.buf.definition, "Go to definition")
    map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
    map("n", "gr", vim.lsp.buf.references, "Go to references")
    map("n", "gi", vim.lsp.buf.implementation, "Go to implementation")
    map("n", "K", vim.lsp.buf.hover, "Hover documentation")
    map("n", "<leader>rn", vim.lsp.buf.rename, "Rename symbol")
    map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, "Code action")
    map("n", "<leader>lf", function()
      vim.lsp.buf.format({ async = true })
    end, "Format buffer")

    -- clangd specific: switch between source file and header (the commands
    -- are registered by clangd's on_attach)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if client and client.name == "clangd" then
      map("n", "<leader>ch", "<cmd>LspClangdSwitchSourceHeader<cr>", "Switch source/header")
    end
  end,
})
