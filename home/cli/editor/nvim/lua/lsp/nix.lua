-- Nix: nixd (lspconfig name: nixd) — flake-aware
-- Dependencies (already installed): nil / nixd / nixfmt (all in
-- extraPackages).
--
-- Provides:
--   - nixpkgs completion (import <nixpkgs> { })
--   - NixOS option completion (nixosConfigurations.nixos.options)
--   - Home Manager option completion (homeConfigurations.<user>.options, see
--     /etc/nixos/flake.nix)
--   - nixfmt formatting (<leader>lf)
--
-- Alternative: nil (lighter, but no option completion); pick one of the two
-- to avoid attaching twice.
-- Note: the home_manager expr requires the flake to provide the
-- homeConfigurations output; rebuild according to the changes in
-- /etc/nixos/flake.nix first, otherwise evaluating that option set fails
-- (nixos completion and formatting are not affected).
vim.lsp.config("nixd", {
  settings = {
    nixd = {
      nixpkgs = {
        expr = "import <nixpkgs> { }",
      },
      formatting = {
        command = { "nixfmt", "-" },
      },
      options = {
        nixos = {
          expr = '(builtins.getFlake "/etc/nixos").nixosConfigurations.nixos.options',
        },
        home_manager = {
          expr = '(builtins.head (builtins.attrValues (builtins.getFlake "/etc/nixos").homeConfigurations)).options',
        },
      },
    },
  },
})

vim.lsp.enable({ "nixd" })
