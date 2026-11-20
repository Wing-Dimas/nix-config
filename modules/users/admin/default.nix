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
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOQOBqvpOITkW2AkCPmygBq/7V0BrWf8gU5rx5GlSgTr wingd@Silverwing"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJCVAhvGpglEI3b62kqXf4XKKhHUwq8Zvqkv+q+Yjyzc"
    ];
  };

  programs.zsh.enable = true;
}
