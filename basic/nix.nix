{ pkgs, username, deploymentPath, ... }:
{
  nix = {
    settings = {
      trusted-users = [ username ];
      experimental-features = [
        "auto-allocate-uids"
        "nix-command"
        "cgroups"
        "flakes"
      ];
      use-cgroups = true;
      use-xdg-base-directories = true;
      auto-optimise-store = true;
      auto-allocate-uids = true;
    };
  };

  programs.nh = {
    enable = true;
    # points at the deployment clone (/etc/nixos); this repository is only
    # the editing source
    flake = deploymentPath;
  };
}
