{ pkgs-stable,... }:
{
  programs.opencode = {
    enable = true;
    package = pkgs-stable.opencode;
  };
}
