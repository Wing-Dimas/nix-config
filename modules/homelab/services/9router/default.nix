{ config, lib, ... }:
{
  options.homelab.services."9router" = {
    enable = lib.mkEnableOption "9Router";
    url = lib.mkOption {
      type = lib.types.str;
      default = "9router.${config.homelab.baseDomain}";
    };
    homepage.name = lib.mkOption {
      type = lib.types.str;
      default = "9Router";
    };
    homepage.description = lib.mkOption {
      type = lib.types.str;
      default = "Router Web Interface";
    };
    homepage.icon = lib.mkOption {
      type = lib.types.str;
      default = "openwrt.svg";
    };
    homepage.category = lib.mkOption {
      type = lib.types.str;
      default = "Services";
    };
  };

  config = lib.mkIf config.homelab.services."9router".enable {
    virtualisation.oci-containers.containers."9router" = {
      image = "docker.io/decolua/9router:latest";
      ports = [ "127.0.0.1:20128:20128" ];
      volumes = [ "/data/volumes/9router:/app/data" ];
      environmentFiles = [ config.age.secrets."9router.env".path ];
      environment = {
        DATA_DIR = "/app/data";
        PORT = "20128";
        HOSTNAME = "0.0.0.0";
        NODE_ENV = "production";
        AUTH_COOKIE_SECURE = "true";
        REQUIRE_API_KEY = "true";
        ENABLE_REQUEST_LOGS = "false";
      };
    };

    systemd.services.podman-9router = {
      unitConfig.RequiresMountsFor = "/data/volumes/9router";
      serviceConfig.Restart = lib.mkForce "always";
    };
  };
}
