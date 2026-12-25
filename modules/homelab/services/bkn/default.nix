{
  config,
  lib,
  ...
}:
let
  cfg = config.homelab.services.bkn;
in
{
  options.homelab.services.bkn = {
    enable = lib.mkEnableOption "BKN CPNS 2026";
    url = lib.mkOption {
      type = lib.types.str;
      default = "bkn.${config.homelab.baseDomain}";
    };
    dataDir = lib.mkOption {
      type = lib.types.path;
      default = "/data/apps/bkn";
    };
    port = lib.mkOption {
      type = lib.types.port;
      default = 3010;
    };
    homepage.name = lib.mkOption {
      type = lib.types.str;
      default = "Formasi CPNS 2026";
    };
    homepage.description = lib.mkOption {
      type = lib.types.str;
      default = "Pencarian Formasi & Jadwal CASN BKN 2026";
    };
    homepage.icon = lib.mkOption {
      type = lib.types.str;
      default = "mdi-briefcase-search";
    };
    homepage.category = lib.mkOption {
      type = lib.types.str;
      default = "Services";
    };
  };

  config = lib.mkIf cfg.enable {
    systemd.tmpfiles.rules = [
      "d ${builtins.dirOf cfg.dataDir} 0755 admin users -"
      "d ${cfg.dataDir} 0750 admin users -"
    ];

    systemd.services.bkn = {
      description = "BKN CPNS 2026 Formasi Server";
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
      wantedBy = [ "multi-user.target" ];

      unitConfig = {
        RequiresMountsFor = cfg.dataDir;
        ConditionPathExists = "${cfg.dataDir}/dist/bkn-server";
      };

      environment = {
        PORT = toString cfg.port;
      };

      serviceConfig = {
        Type = "simple";
        User = "admin";
        Group = "users";
        WorkingDirectory = cfg.dataDir;
        EnvironmentFile = "-${cfg.dataDir}/.env";
        ExecStart = "${cfg.dataDir}/dist/bkn-server";
        Restart = "always";
        RestartSec = 5;

        NoNewPrivileges = true;
        PrivateTmp = true;
        ProtectSystem = "strict";
        ReadWritePaths = [ cfg.dataDir ];
      };
    };
  };
}
