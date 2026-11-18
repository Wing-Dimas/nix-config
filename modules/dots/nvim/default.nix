{ pkgs, ... }:

{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    sideloadInitLua = true;
    viAlias = true;
    vimAlias = true;
    vimdiffAlias = true;

    extraPackages = with pkgs; [
      # Language Servers (LSP)
      bash-language-server
      gopls
      helm-ls
      lua-language-server
      nixd
      pyright
      tofu-ls
      vscode-langservers-extracted
      yaml-language-server

      # Formatters & Linters
      eslint
      golangci-lint
      gotools
      hadolint
      markdownlint-cli
      nixfmt
      opentofu
      prettier
      ruff
      shfmt
      stylua
      tflint

      # Build tools & runtime helpers for plugins
      gcc
      git
      fd
      ripgrep
      tree-sitter
    ];
  };

  xdg.configFile."nvim" = {
    source = ./lazyvim;
    recursive = true;
  };
}
