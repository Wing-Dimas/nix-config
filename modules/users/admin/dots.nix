{ pkgs, ... }:

let
  home = {
    username = "admin";
    homeDirectory = "/home/admin";
    stateVersion = "26.05";
  };
in
{
  inherit home;

  imports = [
    ./age.nix
    ./gitconfig.nix
    ../../dots/zsh
    ../../dots/tmux
    ../../dots/fastfetch
    ../../dots/opencode
    ../../dots/nvim
    ../../dots/btop
    ../../dots/pi
    ../../dots/antigravity
  ];

  programs.home-manager.enable = true;
}
