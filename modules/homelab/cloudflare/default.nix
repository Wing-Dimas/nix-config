{ config, lib, ... }:
{
  options.homelab.services.cloudflared.enable = lib.mkEnableOption "cloudflared";
  config = lib.mkIf config.homelab.services.cloudflared.enable (import ./service.nix { inherit config; });
}
