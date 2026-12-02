{ config, ... }:
{
  programs.starship = {
    enable = true;

    # By default the starship module points the global STARSHIP_CONFIG at
    # ~/.config/starship.toml, but this configuration does not generate that
    # file (the themes are split per shell, see below), so the default pointer
    # would dangle. Point it at the existing tokyo-night preset (managed by the
    # home.file below) so that any shell without its own theme still gets one
    # that really exists.
    configPath = "${config.xdg.configHome}/tokyo-night.toml";
  };

  # The two theme presets:
  #   tokyo-night.toml      → zsh (the global default)
  #   gruvbox-rainbow.toml  → fish
  home.file.".config" = {
    source = ./presets;
    recursive = true;
  };
}
