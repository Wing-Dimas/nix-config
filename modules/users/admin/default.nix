{ pkgs, ... }:

{
  nix.settings.trusted-users = [ "root" "admin" ];

  users.users.admin = {
    isNormalUser = true;
    description = "Server Administrator";
    uid = 1000;
    shell = pkgs.zsh;
    linger = true;
    extraGroups = [
      "wheel"
      "networkmanager"
      "docker"
      "podman"
      "video"
      "input"
    ];
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILfpvT2ekh0hG5lnFI90h+CjwG32ifP0UdO+xX+DpYiO silverwing@silverwingos"
    ];
  };

  programs.zsh.enable = true;
}
