{
  config,
  lib,
  ...
}:
{
  options.homelab.services.omniroute.enable = lib.mkEnableOption "OmniRoute";

  config = lib.mkIf config.homelab.services.omniroute.enable {
    virtualisation.oci-containers.containers."omniroute" = {
      image = "docker.io/diegosouzapw/omniroute:latest";
      ports = [ "127.0.0.1:20130:20130" ];
      volumes = [ "/data/volumes/omniroute:/app/data" ];
      environmentFiles = [ config.age.secrets."omniroute.env".path ];
      environment = {
        DATA_DIR = "/app/data";
        PORT = "20130";
        DASHBOARD_PORT = "20130";
        HOSTNAME = "0.0.0.0";
        NODE_ENV = "production";
        AUTH_COOKIE_SECURE = "true";
        REQUIRE_API_KEY = "true";
        ENABLE_REQUEST_LOGS = "false";
      };
    };

    # Image jalan sebagai user `node` (uid 1000) = admin di host, jadi volume
    # data harus milik uid itu. Sama seperti /data/volumes/9router.
    systemd.tmpfiles.rules = [ "d /data/volumes/omniroute 0750 admin users -" ];

    systemd.services.podman-omniroute = {
      unitConfig.RequiresMountsFor = "/data/volumes/omniroute";
      serviceConfig.Restart = lib.mkForce "always";
    };
  };
}
