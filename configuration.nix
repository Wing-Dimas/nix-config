{ ... }:

{
  imports = [
    ./modules/machines/nixos/_common
    ./modules/machines/nixos/nix-server/configuration.nix
    ./modules/users/admin
    ./modules/services
    ./modules/containers/podman.nix
    ./modules/networking/tailscale.nix
  ];
}
