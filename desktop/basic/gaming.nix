{ pkgs, ... }:
{
  programs.gamescope = {
    enable = true;
    capSysNice = true;
  };

  programs.steam = {
    enable = true;
    extest.enable = true;
    gamescopeSession.enable = true;
    extraCompatPackages = with pkgs; [
      proton-ge-bin
    ];
    fontPackages = with pkgs; [
      source-han-sans
    ];
  };

  # Heroic has no NixOS module in nixpkgs, so install the package directly.
  # gamescope and gamemode are not part of Heroic's runtime environment by default.
  environment.systemPackages = [
    (pkgs.heroic.override {
      extraPkgs = pkgs: with pkgs; [
        gamescope
        gamemode
      ];
    })
  ];

  # Starts the gamemoded system service; only needed for gamemode.
  programs.gamemode.enable = true;
}
