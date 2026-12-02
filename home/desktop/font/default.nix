{ ... }:
{
  fonts = {
    fontconfig = {
      # defaultFonts (serif/sansSerif/monospace/emoji) are managed centrally by
      # the system level basic/font.nix, so the same list is not duplicated here.

      configFile = {
        # let fontconfig pick up the system wide fonts
        nix = {
          enable = true;
          priority = 99;
          label = "nix";
          text = ''
            <?xml version="1.0"?>
            <!DOCTYPE fontconfig SYSTEM "urn:fontconfig:fonts.dtd">
            <fontconfig>
              <!-- NIX_PROFILE is the path to your Nix profile. See Nix Reference Manual for details. -->
              <dir prefix="cwd">NIX_PROFILE/lib/X11/fonts</dir>
              <dir prefix="cwd">NIX_PROFILE/share/fonts</dir>
            </fontconfig>
          '';
        };
      };
    };
  };
}
