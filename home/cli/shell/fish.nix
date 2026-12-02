{ pkgs, commonAliases, ... }:
{
  programs.fish = {
    enable = true;
    shellAliases = commonAliases;

    plugins = [
      {
        name = "autopair";
        inherit (pkgs.fishPlugins.autopair) src;
      }
    ];

    # only executed in interactive shells
    interactiveShellInit = ''
      if test "$SHLVL" -eq 1
        fastfetch
      end
      set -g fish_greeting ""

      # pass <C-s> through to the program (disable XOFF flow control) so that
      # nvim can save
      stty -ixon
    '';

    # starship theme: the fish specific theme, used by every fish instance
    # (interactive or not).
    #
    # Why shellInit and not interactiveShellInit:
    # Home Manager's starship module writes the global
    # home.sessionVariables.STARSHIP_CONFIG (see the configPath in
    # home/cli/starship/default.nix, which points at zsh's tokyo-night theme),
    # and fish's config.fish sources those global session variables
    # unconditionally at the top, so non-interactive fish (fish -c,
    # #!/usr/bin/env fish scripts) picks them up as well.
    # shellInit runs after the global session variables in config.fish, so it
    # can override them and fish always gets its own theme.
    #
    # It has to be exported: starship is a child process and can only read its
    # configuration from the environment.
    shellInit = ''
      set -gx STARSHIP_CONFIG $HOME/.config/gruvbox-rainbow.toml
    '';
  };
}
