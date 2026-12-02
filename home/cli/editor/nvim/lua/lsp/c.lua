-- C/C++: clangd (provided by clang-tools)
-- Without a compile_commands.json, clangd still does basic completion and
-- diagnostics for single files.
-- The cmd options are overridden with a more useful set for analysis; the
-- :LspClangdSwitchSourceHeader / :LspClangdShowSymbolInfo commands that
-- on_attach registers keep the lspconfig defaults.
vim.lsp.config("clangd", {
  cmd = {
    "clangd",
    "--background-index",
    "--clang-tidy",
    "--header-insertion=iwyu",
    "--completion-style=detailed",
  },
})

vim.lsp.enable({ "clangd" })
