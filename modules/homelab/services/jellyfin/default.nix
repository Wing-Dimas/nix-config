{
  pkgs,
  lib,
  config,
  ...
}:

let
  videoDir = "/data/videos";
in
{
  options.homelab.services.jellyfin = {
    enable = lib.mkEnableOption "Jellyfin";
    url = lib.mkOption {
      type = lib.types.str;
      default = "jellyfin.${config.homelab.baseDomain}";
    };
    homepage.name = lib.mkOption {
      type = lib.types.str;
      default = "Jellyfin";
    };
    homepage.description = lib.mkOption {
      type = lib.types.str;
      default = "The Free Software Media System";
    };
    homepage.icon = lib.mkOption {
      type = lib.types.str;
      default = "jellyfin.svg";
    };
    homepage.category = lib.mkOption {
      type = lib.types.str;
      default = "Media";
    };
  };

  config = lib.mkIf config.homelab.services.jellyfin.enable {
    services.jellyfin = {
      enable = true;
      # Buka port 8096, 8920 (TCP) dan port 1900, 7359 (UDP untuk DLNA & auto-discovery LG TV)
      openFirewall = true;
    };

    # Izinkan Jellyfin membaca file yang dibuat oleh user di grup users
    users.users.jellyfin.extraGroups = [ "users" ];

    # Paket FFmpeg yang dioptimalkan khusus untuk Jellyfin
    environment.systemPackages = with pkgs; [
      jellyfin-ffmpeg
    ];

    # Pastikan HDD /data sudah ter-mount sebelum Jellyfin dijalankan
    systemd.services.jellyfin.unitConfig.RequiresMountsFor = videoDir;
  };
}
