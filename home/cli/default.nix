{ ... }:
{
  imports = [
    ./fastfetch.nix
    ./eza.nix
    # ./btop.nix
    ./tldr.nix
    ./packages.nix
    ./git.nix
    ./bat.nix
    ./starship
    ./shell
    ./filemgr
    ./editor
    ./agent
  ];
}
