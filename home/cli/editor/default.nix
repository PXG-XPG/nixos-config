{ pkgs, ... }:
{
  programs.neovim = {
    enable = true;
    sideloadInitLua = false;

    extraPackages = with pkgs; [
      tree-sitter
      gcc

      # LSP servers
      nil   # Nix language server (oxalica/nil)
      nixd  # Nix language server (nix-community)
      lua-language-server
      clang-tools     # provides clangd

      # DAP adapter (provides lldb-dap)
      lldb

      # search & replace (required by grug-far)
      ripgrep

      # formatter
      nixfmt

      # file search (required by fzf-lua)
      fzf
      fd

      # image preview
      imagemagick
      chafa      # image preview for fzf-lua (kitty graphics protocol)

      bash-language-server   # provides bashls
      shellcheck             # used by bashls for linting and diagnostics
      shfmt                  # optional: formatting (<leader>lf)

      basedpyright   # provides basedpyright-langserver
      ruff           # lint + format
      python3        # used by basedpyright to resolve imports and infer types
    ];
  };

  home.file.".config/nvim" = {
    source = ./nvim;
    recursive = true;
  };
}
