{ ... }:

{
  imports = [
    ./networking/tailscale.nix
    ./containers/podman.nix
    ./services
  ];
}
