
{
  lib,
  config,
  ...
}:

let
  mediaLocation = "/data/volumes/immich";
in
{
  options.homelab.services.immich = {
    enable = lib.mkEnableOption "Immich";
    url = lib.mkOption {
      type = lib.types.str;
      default = "immich.${config.homelab.baseDomain}";
    };
    homepage.name = lib.mkOption {
      type = lib.types.str;
      default = "Immich";
    };
    homepage.description = lib.mkOption {
      type = lib.types.str;
      default = "Self-hosted photo and video management solution";
    };
    homepage.icon = lib.mkOption {
      type = lib.types.str;
      default = "immich.svg";
    };
    homepage.category = lib.mkOption {
      type = lib.types.str;
      default = "Media";
    };
  };

  config = lib.mkIf config.homelab.services.immich.enable {
    nixpkgs.config.permittedInsecurePackages = [
      "immich-2.7.5"
    ];

    # Immich native NixOS service
    services.immich = {
      enable = true;

      host = "0.0.0.0";
      port = 2283;
      openFirewall = true;

      mediaLocation = mediaLocation;

      # Kebutuhan server dengan RAM terbatas
      machine-learning.enable = false;

      # Database dan Redis dikelola modul Immich
      database.enable = true;
      redis.enable = true;
    };

    # Membuat direktori media dengan permission privat
    systemd.tmpfiles.rules = [
      "d ${mediaLocation} 0700 immich immich -"
    ];

    # Pastikan HDD sudah ter-mount sebelum Immich dijalankan
    systemd.services.immich-server.unitConfig.RequiresMountsFor =
      mediaLocation;
  };
}
