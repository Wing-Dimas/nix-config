{
  lib,
  config,
  ...
}:
let
  cfg = config.homelab.services.qdrant;
in
{
  options.homelab.services.qdrant = {
    enable = lib.mkEnableOption "Qdrant Vector Database";
    url = lib.mkOption {
      type = lib.types.str;
      default = "qdrant.${config.homelab.baseDomain}/dashboard";
    };
    homepage.name = lib.mkOption {
      type = lib.types.str;
      default = "Qdrant";
    };
    homepage.description = lib.mkOption {
      type = lib.types.str;
      default = "Vector Search Engine for AI applications";
    };
    homepage.icon = lib.mkOption {
      type = lib.types.str;
      default = "qdrant.svg";
    };
    homepage.category = lib.mkOption {
      type = lib.types.str;
      default = "Services";
    };
  };

  config = lib.mkIf cfg.enable {
    services.qdrant = {
      enable = true;
      settings = {
        service = {
          host = "127.0.0.1";
          http_port = 6333;
          grpc_port = 6334;
        };
        telemetry_disabled = true;
      };
    };

    systemd.services.qdrant.serviceConfig.EnvironmentFile = config.age.secrets."qdrant.env".path;
  };
}
