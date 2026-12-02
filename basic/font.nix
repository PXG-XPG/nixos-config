{ pkgs, ... }:
let
  # Mount options for the bind mounts
  mountOptions = [
    "ro"
    "x-gvfs-hide"
    # Resolves symlinks as if they were real files
    # Needed for things like OnlyOffice
    "resolve-symlinks"
  ];
in
{
  fonts = {
    enableDefaultPackages = false;
    fontDir.enable = true;

    packages = with pkgs; [
      # Google's Noto fonts, full Unicode coverage
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji

      maple-mono.NF-CN
      nerd-fonts.jetbrains-mono

      # Chinese fonts
      source-han-mono
      source-han-sans
      source-han-serif
      lxgw-wenkai-screen

      # Twitter's emoji font
      twitter-color-emoji
    ];

    fontconfig = {
      defaultFonts = {
        serif = [
          "Source Serif 4"
          # Chinese: serif (called Ming in Hong Kong / Taiwan)
          "Source Han Serif SC" # Source Han Serif
          "Source Han Serif TC"
        ];
        sansSerif = [
          # Latin: sans serif (no serifs at the ends of the strokes; usually
          # used for on-screen reading)
          "Source Sans 3"
          # Chinese: sans serif (Hei)
          "LXGW WenKai Screen" # LXGW WenKai, screen reading edition
          "Source Han Sans SC" # Source Han Sans
          "Source Han Sans TC"
        ];
        monospace = [
          # Chinese
          "Maple Mono NF CN"
          "Source Han Mono SC" # Source Han Mono
          "Source Han Mono TC"
          # Latin
          "JetBrainsMono Nerd Font"
        ];

        emoji = [
          "Twitter Color Emoji"
        ];
      };

      antialias = true; # antialiasing
      hinting.enable = false; # disable hinting - unnecessary on high resolution screens
      subpixel = {
        rgba = "rgb"; # IPS panels use an RGB subpixel layout
      };
    };
  };

  system.fsPackages = [ pkgs.bindfs ];

  # Fonts
  fileSystems."/usr/share/fonts" = {
    device = "/run/current-system/sw/share/X11/fonts";
    fsType = "fuse.bindfs";
    options = mountOptions;
  };

  # Icons
  fileSystems."/usr/share/icons" = {
    device = "/run/current-system/sw/share/icons";
    fsType = "fuse.bindfs";
    options = mountOptions;
  };

  # Themes
  fileSystems."/usr/share/themes" = {
    device = "/run/current-system/sw/share/themes";
    fsType = "fuse.bindfs";
    options = mountOptions;
  };
}
