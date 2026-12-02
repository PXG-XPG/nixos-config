{ config, pkgs, ... }:
{
  programs.yazi = {
    enable = true;
    enableZshIntegration = true;
    enableFishIntegration = true;
    shellWrapperName = "y";

    settings = {
      mgr = {
        show_hidden = true;
      };

      tasks = {
        image_alloc = 0;
      };

      preview = {
        max_width = 1000;
        max_height = 1000;
      };

      plugin = {
        prepend_previewers = [
          { url = "*.md"; run = ''piper -- CLICOLOR_FORCE=1 glow -w=$w -s=dark "$1"''; }
          { url = "*.csv"; run = ''piper -- bat -p --color=always "$1"''; }
          { url = "*/"; run = ''piper -- eza -TL=3 --color=always --icons=always --group-directories-first --no-quotes "$1"''; }
        ];
      };
    };

    theme = {
      icon = {
        append_dirs = [
          { name = "Projects"; text = "󰲋"; fg = "lightblue"; }
        ];
      };
    };

    plugins = {
      diff = pkgs.yaziPlugins.diff;
      chmod = pkgs.yaziPlugins.chmod;
      starship = pkgs.yaziPlugins.starship;
      full-border = pkgs.yaziPlugins.full-border;
      jump-to-char = pkgs.yaziPlugins.jump-to-char;
      lazygit = pkgs.yaziPlugins.lazygit;
      piper = pkgs.yaziPlugins.piper;
    };

    initLua = ''
      require("starship"):setup()
      require("full-border"):setup()
    '';

    keymap = {
      mgr.append_keymap = [
        { on = [ "g" "C" ]; run = "cd ${config.home.homeDirectory}/nixos-config"; desc = "Go to config-repo"; }
        { on = [ "c" "m" ]; run = "plugin chmod"; desc = "Chmod on selected files"; }
        { on = [ "F" ]; run = "plugin jump-to-char"; desc = "Jump to char"; }
      ];
      mgr.prepend_keymap = [
        { on = [ "<C-d>" ]; run = "plugin diff"; desc = "Diff the selected with the hovered file"; }
        { on = [ "g" "i" ]; run = "plugin lazygit"; desc = "Run lazygit"; }
      ];
    };
  };
}
