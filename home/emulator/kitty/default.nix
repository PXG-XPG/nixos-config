{ pkgs, ... }:
{
  home.packages = [ pkgs.kitty ];

  # The configuration is managed by Nix (it ends up in the store) instead of
  # using an out-of-store symlink into /etc/nixos:
  # 1) no hardcoded deployment path, so it keeps working on another machine
  #    or in another directory
  # 2) no uncommitted changes are left behind in the deployment clone, which
  #    would make the next `git pull` conflict
  # The workflow is the same as for everything else: edit here -> commit & push
  # -> `just sync` -> `just build`
  home.file.".config/kitty" = {
    source = ./kitty;
    recursive = true;
  };
}
