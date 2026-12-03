{ config, pkgs, commonAliases, ... }:
{
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    enableVteIntegration = true;
    autocd = true;
    autosuggestion = {
      enable = true;
      strategy = [ "history" "completion" ];
    };
    defaultKeymap = "emacs";
    shellAliases = commonAliases;
    fastSyntaxHighlighting = {
      enable = true;
      settings = {
        "chroma-," = "→chroma/-precommand.ch";
        chroma-comma = "→chroma/-precommand.ch";
        use_brackets = "0";
      };
    };

    history = {
      ignoreDups = true;
      ignoreSpace = true;
      expireDuplicatesFirst = true;
      share = true;
      extended = true;
      size = 50000;
      save = 50000;
      ignorePatterns = [ "* --password*" "* *token*" ];
    };

    setOptions = [
      "HIST_REDUCE_BLANKS"
      "HIST_SAVE_NO_DUPS"
      "HIST_FIND_NO_DUPS"
      "NO_BEEP"
    ];

    plugins = [
      {
        name = "autopair";
        inherit (pkgs.zsh-autopair) src;
        file = "zsh-autopair.plugin.zsh";
      }
      {
        name = "fzf-tab";
        src = pkgs.zsh-fzf-tab;
        file = "share/fzf-tab/fzf-tab.plugin.zsh";
      }
      {
        name = "zsh-fzf-history-search";
        src = pkgs.zsh-fzf-history-search;
        file = "share/zsh-fzf-history-search/zsh-fzf-history-search.plugin.zsh";
      }
    ];

    # zsh specific theme: applied unconditionally to every zsh instance.
    #
    # Why envExtra (~/.zshenv) and not sessionVariables / initContent:
    # - sessionVariables: Home Manager writes it with an "only source this once"
    #   guard (__HM_ZSH_SESS_VARS_SOURCED, which is exported into the child
    #   environment), so nested zsh instances skip it and keep the inherited
    #   value.
    # - initContent: lands in ~/.zshrc, which only interactive zsh reads, so
    #   non-interactive zsh (zsh -c) keeps the inherited value as well.
    # envExtra lands in ~/.zshenv, which every zsh instance reads
    # (interactive or not, login or not), and it has no once-guard, so it can
    # unconditionally override the value inherited from the parent process.
    envExtra = ''
      export STARSHIP_CONFIG="${config.home.homeDirectory}/.config/tokyo-night.toml"
    '';

    # custom zshrc content goes here
    initContent = ''
      if [[ $SHLVL -eq 1 ]]; then
        fastfetch
      fi

      # pass <C-s> through to the program (disable XOFF flow control) so that
      # nvim can save
      stty -ixon

      autoload -Uz edit-command-line
      zle -N edit-command-line
      bindkey '^x^e' edit-command-line

      sudo-command-line() {
        [[ -z $BUFFER ]] && LBUFFER="$(fc -ln -1)"
        if [[ $BUFFER == sudo\ * ]]; then
          LBUFFER="''${LBUFFER#sudo }"
        else
          LBUFFER="sudo $LBUFFER"
        fi
      }
      zle -N sudo-command-line
      bindkey '\es' sudo-command-line

      bindkey '^[[H' beginning-of-line
      bindkey '^[[F' end-of-line
      bindkey '^[OH' beginning-of-line
      bindkey '^[OF' end-of-line
      bindkey '^[[1~' beginning-of-line
      bindkey '^[[4~' end-of-line

      # Highlighting of the freshly pasted text.
      #
      # zsh marks the text that was just pasted with the "paste" context of
      # zle_highlight.  The default ("paste:standout") is reverse video, which
      # the terminal renders as a solid background colour; because
      # fast-syntax-highlighting additionally paints the pasted word red, the
      # result is a red block of text instead of red text.
      #
      # "paste:fg=red" highlights the pasted text with a red foreground colour
      # and leaves the background alone.  The remaining contexts are listed
      # explicitly to keep the zsh defaults for them.
      zle_highlight=(
        region:standout
        special:standout
        suffix:bold
        isearch:underline
        paste:fg=red
      )
    '';
  };
}
