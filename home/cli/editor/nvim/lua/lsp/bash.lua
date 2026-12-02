-- Bash: bash-language-server (lspconfig name: bashls)
-- Dependencies (NixOS): add these to the extraPackages in
-- /etc/nixos/home/cli/editor/default.nix:
--   bash-language-server   # the LSP itself
--   shellcheck             # diagnostics/lint (bashls uses it for the checks)
--   shfmt                  # optional: formatting (<leader>lf)
-- After installing them run sudo nixos-rebuild switch and restart nvim.
-- There is no equivalent of compile_commands.json; completion and diagnostics
-- work for single files as well.
vim.lsp.config("bashls", {})

vim.lsp.enable({ "bashls" })
