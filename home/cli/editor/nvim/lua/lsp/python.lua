-- Python: basedpyright (type checking / completion) + ruff (lint / format)
-- Dependencies (NixOS): add these to the extraPackages in
-- /etc/nixos/home/cli/editor/default.nix:
--   basedpyright   # the LSP itself (a node package, contains
--                  # basedpyright-langserver)
--   ruff           # lint + format (a Rust binary, no python dependency)
--   python3        # used by basedpyright to resolve imports and infer types
--                  # (optional but recommended)
-- After installing them run sudo nixos-rebuild switch and restart nvim.
--
-- The two have different jobs: basedpyright does type checking, completion,
-- hover and rename, ruff does lint diagnostics and <leader>lf formatting;
-- they do not conflict.
-- The default basedpyright settings come from lspconfig (autoSearchPaths,
-- diagnosticMode=openFilesOnly).
vim.lsp.config("basedpyright", {})

-- ruff LSP: diagnostics + code actions + formatting
vim.lsp.config("ruff", {})

vim.lsp.enable({ "basedpyright", "ruff" })
