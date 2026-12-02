{ pkgs, ... }:
{
  home.packages = [ pkgs.wezterm ];

  # Same as kitty: the configuration is managed by Nix instead of being
  # symlinked out-of-store into /etc/nixos
  home.file.".config/wezterm" = {
    source = ./wezterm;
    recursive = true;
  };
}
