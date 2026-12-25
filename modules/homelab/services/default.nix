{ config, lib, pkgs, ... }:
let
  # These modules only define configuration; register their settings conditionally.
  profiles = {
    caddy = ./caddy;
    postgresql = ./postgresql;
    redis = ./redis;
  };
in

{
  options.homelab = {
    services = lib.mapAttrs (name: _: {
      enable = lib.mkEnableOption name;
    }) profiles;
  };

  imports = [
    ./9router
    ./pihole
    ./bkn
    ./garage
    ./homepage
    ./immich
    ./jellyfin
    ./navidrome
    ./omniroute
    ./qdrant
  ];

  config = lib.mkMerge (lib.mapAttrsToList (name: path:
    lib.mkIf config.homelab.services.${name}.enable (import path { inherit config lib pkgs; })
  ) profiles);
}
