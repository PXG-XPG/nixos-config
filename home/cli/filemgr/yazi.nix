{ config, pkgs, ... }:
let
  # The upstream yazi package. It is wrapped below so that the "yazi"
  # executable that ends up in $PATH goes through the fcitx5 wrapper.
  yazi = pkgs.yazi.override { extraPackages = [ pkgs.fcitx5 ]; };

  # Wrapper that keeps the fcitx5 input method out of yazi's way.
  #
  # fcitx5 runs on Wayland through the text-input-v3 protocol, which kitty
  # implements. While the Chinese input method is active, kitty hands every
  # key press to fcitx5 instead of forwarding it to the terminal, so the
  # navigation keys (h, j, k, l, ...) never reach yazi and the cursor does
  # not move. The bytes are not merely mis-interpreted by yazi, they never
  # arrive at all, so yazi itself cannot do anything about it.
  #
  # The wrapper therefore forces the English keyboard layout for as long as
  # yazi is running and restores the previous layout on exit. Chinese can
  # still be typed inside yazi through the "fcitx5" plugin below, which
  # switches the input method on demand.
  yaziFcitx5Wrapper = pkgs.writeShellApplication {
    name = "yazi-fcitx5";
    text = ''
      # The real yazi binary. The upstream package is used here rather than
      # "yazi-unwrapped", because only the former puts the runtime
      # dependencies of the previewers on the PATH.
      YAZI_BIN="${yazi}/bin/yazi"

      # The input method used while yazi is running.
      IM_ENGLISH="keyboard-us"

      # Print the name of the currently active input method, e.g. "pinyin".
      current_im() {
        fcitx5-remote -n 2>/dev/null
      }

      # Switch to the given input method by name. Silently does nothing when
      # fcitx5 is not running, so the wrapper stays harmless without it.
      switch_im() {
        local im="''$1"
        [ -n "$im" ] || return 0
        fcitx5-remote -s "$im" >/dev/null 2>&1 || true
      }

      # The input method that was active before yazi started.
      ORIGINAL_IM=""

      # Restore the input method that was active before yazi started.
      restore() {
        switch_im "$ORIGINAL_IM"
      }

      # Without fcitx5 there is nothing to do; run yazi unchanged.
      if ! fcitx5-remote --check >/dev/null 2>&1; then
        exec "$YAZI_BIN" "$@"
      fi

      ORIGINAL_IM="$(current_im)"
      [ -n "$ORIGINAL_IM" ] || ORIGINAL_IM="$IM_ENGLISH"

      # Already in English, no need to switch anything.
      if [ "$ORIGINAL_IM" = "$IM_ENGLISH" ]; then
        exec "$YAZI_BIN" "$@"
      fi

      switch_im "$IM_ENGLISH"

      # yazi handles SIGINT by ignoring it, so the user quits it with "q".
      # The signals that do end yazi (SIGTERM, SIGQUIT, SIGHUP) are caught
      # here and forwarded to it, so that it can shut down on its own; the
      # EXIT trap then restores the input method.
      #
      # yazi is started in the background and waited for, because bash does
      # not run its traps while it is blocked on a foreground child: the
      # signal would be delivered to the child and the shell would never get
      # the chance to restore the input method. The background job stays in
      # the same process group, so the terminal still delivers Ctrl+C and
      # Ctrl+Z to yazi as usual.
      forward() {
        kill -"$1" "$CHILD" 2>/dev/null || true
      }

      trap 'forward TERM' TERM
      trap 'forward QUIT' QUIT
      trap 'forward HUP' HUP
      trap 'restore' EXIT

      "$YAZI_BIN" "$@" &
      CHILD=$!
      wait "$CHILD"
    '';
    runtimeInputs = [ pkgs.fcitx5 ];
  };
in
{
  programs.yazi = {
    enable = true;
    enableZshIntegration = true;
    enableFishIntegration = true;
    shellWrapperName = "y";

    # Replace the yazi binary with the wrapper above. The upstream package
    # is kept for everything else (the config directory, the "ya" CLI tool,
    # the runtime dependencies), only the "yazi" executable is swapped.
    package = pkgs.symlinkJoin {
      name = "yazi-fcitx5";
      paths = [ yazi ];
      postBuild = ''
        rm -f $out/bin/yazi
        ln -s ${yaziFcitx5Wrapper}/bin/yazi-fcitx5 $out/bin/yazi
      '';
    };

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
      require("fcitx5"):setup()
    '';

    keymap = {
      mgr.append_keymap = [
        { on = [ "g" "C" ]; run = "cd ${config.home.homeDirectory}/nixos-config"; desc = "Go to config-repo"; }
        { on = [ "c" "m" ]; run = "plugin chmod"; desc = "Chmod on selected files"; }
        { on = [ "F" ]; run = "plugin jump-to-char"; desc = "Jump to char"; }
        # Toggle the fcitx5 input method, so that Chinese can be typed where
        # it is actually needed (creating a file, renaming it, searching).
        { on = [ "<C-Space>" ]; run = "plugin fcitx5"; desc = "Toggle the Chinese input method"; }
      ];
      mgr.prepend_keymap = [
        { on = [ "<C-d>" ]; run = "plugin diff"; desc = "Diff the selected with the hovered file"; }
        { on = [ "g" "i" ]; run = "plugin lazygit"; desc = "Run lazygit"; }
      ];
    };
  };

  # The fcitx5 plugin is not shipped as a nixpkgs package, so it is installed
  # as a plain directory instead of being listed under `programs.yazi.plugins`.
  # Its `setup()` is called from `initLua` above, which subscribes to the
  # events that drive the automatic switching.
  xdg.configFile."yazi/plugins/fcitx5.yazi" = {
    source = ./yazi/plugins/fcitx5.yazi;
    recursive = true;
  };
}
