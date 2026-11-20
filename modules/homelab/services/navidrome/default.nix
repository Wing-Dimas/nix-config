{
  lib,
  config,
  ...
}:

let
  musicDir = "/data/music";
in
{
  options.homelab.services.navidrome = {
    enable = lib.mkEnableOption "Navidrome";
    url = lib.mkOption {
      type = lib.types.str;
      default = "music.${config.homelab.baseDomain}";
    };
    homepage.name = lib.mkOption {
      type = lib.types.str;
      default = "Navidrome";
    };
    homepage.description = lib.mkOption {
      type = lib.types.str;
      default = "Modern Music Server and Streamer";
    };
    homepage.icon = lib.mkOption {
      type = lib.types.str;
      default = "navidrome.svg";
    };
    homepage.category = lib.mkOption {
      type = lib.types.str;
      default = "Media";
    };
  };

  config = lib.mkIf config.homelab.services.navidrome.enable {
    services.navidrome = {
      enable = true;
      openFirewall = true;
      settings = {
        Address = "0.0.0.0";
        Port = 4533;
        MusicFolder = musicDir;
        # Scan folder secara otomatis setiap 1 jam jika ada lagu baru
        ScanSchedule = "@every 1h";
        # Cache hasil transcode agar pemutaran berulang instan
        TranscodingCacheSize = "1GB";
        # Izinkan pengaturan transcoding dari Web UI
        EnableTranscodingConfig = true;
      };
    };

    # Pastikan HDD /data sudah ter-mount sebelum Navidrome dijalankan
    systemd.services.navidrome.unitConfig.RequiresMountsFor = musicDir;
  };
}
