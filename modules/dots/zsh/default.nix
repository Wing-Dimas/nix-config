{ pkgs, ... }:
{
  home.packages = with pkgs; [
    grc
  ];

  programs = {
    fzf = {
      enable = true;
      enableZshIntegration = true;
      enableNushellIntegration = false;
      colors = {
        fg = "#D8DEE9";
        bg = "#2E3440";
        hl = "#A3BE8C";
        "fg+" = "#D8DEE9";
        "bg+" = "#434C5E";
        "hl+" = "#A3BE8C";
        pointer = "#BF616A";
        info = "#4C566A";
        spinner = "#4C566A";
        header = "#4C566A";
        prompt = "#81A1C1";
        marker = "#EBCB8B";
      };
    };

    starship = {
      enable = true;
      settings = {
        add_newline = false;
        aws.disabled = true;
        gcloud.disabled = true;
      };
    };

    zoxide = {
      enable = true;
      enableZshIntegration = true;
      options = [ "--cmd cd" ];
    };

    direnv = {
      enable = true;
      enableZshIntegration = true;
      nix-direnv.enable = true;
    };

    zsh = {
      enable = true;
      enableCompletion = true;
      autosuggestion.enable = true;
      syntaxHighlighting.enable = true;

      history = {
        size = 50000;
        save = 50000;
        path = "$HOME/.zsh_history";
        ignoreAllDups = true;
        share = true;
      };

      shellAliases = {
        ll = "ls -lah";
        la = "ls -A";
        c = "clear";
        grep = "grep --color=auto";

        v = "nvim";
        vi = "nvim";

        gs = "git status -sb";
        gl = "git log --oneline --graph --decorate";

        rebuild = "sudo nixos-rebuild switch --flake /etc/nixos#nix-server";
        ipp = "curl ipinfo.io/ip";
        aspm = "sudo lspci -vv | awk '/ASPM/{print $0}' RS= | grep --color -P '(^[a-z0-9:.]+|ASPM )'";
      };

      initContent = ''
        # Cycle back in the suggestions menu using Shift+Tab
        bindkey '^[[Z' reverse-menu-complete

        # Make Ctrl+W remove one path segment instead of the whole path
        WORDCHARS=''${WORDCHARS/\/}

        # Highlight the selected suggestion
        zstyle ':completion:*' list-colors ''${(s.:.)LS_COLORS}
        zstyle ':completion:*' menu yes=long select

        export EDITOR=nvim || export EDITOR=vim
        export LANG=en_US.UTF-8
        export LC_CTYPE=en_US.UTF-8

        bindkey -e

        if command -v motd &> /dev/null; then
          motd
        fi
      '';
    };
  };
}
