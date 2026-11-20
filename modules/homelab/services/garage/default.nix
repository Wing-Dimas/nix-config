{
  pkgs,
  lib,
  config,
  ...
}:

let
  storageLocation = "/data/volumes/garage";
  metaLocation = "/var/lib/garage/meta";
in
{
  options.homelab.services.garage = {
    enable = lib.mkEnableOption "Garage";
    url = lib.mkOption {
      type = lib.types.str;
      default = "s3-admin.${config.homelab.baseDomain}";
    };
    homepage.name = lib.mkOption {
      type = lib.types.str;
      default = "Garage S3 Admin";
    };
    homepage.description = lib.mkOption {
      type = lib.types.str;
      default = "Distributed S3-compatible object storage service";
    };
    homepage.icon = lib.mkOption {
      type = lib.types.str;
      default = "aws-s3.svg";
    };
    homepage.category = lib.mkOption {
      type = lib.types.str;
      default = "Services";
    };
  };

  config = lib.mkIf config.homelab.services.garage.enable {
    # garage 1.3.1 ditandai EOL di nixpkgs-unstable; masih dipakai sampai
    # migrasi ke 2.x.
    nixpkgs.config.permittedInsecurePackages = [ "garage-1.3.1" ];

    services.garage = {
      enable = true;
      package = pkgs.garage;
      environmentFile = config.age.secrets."garage.env".path;

      settings = {
        metadata_dir = metaLocation;
        data_dir = storageLocation;
        db_engine = "sqlite";

        replication_factor = 1;

        rpc_bind_addr = "127.0.0.1:3901";
        rpc_public_addr = "127.0.0.1:3901";

        s3_api = {
          api_bind_addr = "127.0.0.1:3900";
          s3_region = "auto";
          root_domain = ".s3.wingdimas.my.id";
        };

        admin = {
          api_bind_addr = "127.0.0.1:3903";
        };
      };
    };

    # Dashboard Garage: container khairul169/garage-webui, host network agar
    # menjangkau admin API di 127.0.0.1:3903 dan S3 API di 127.0.0.1:3900.
    virtualisation.oci-containers.containers."garage-webui" = {
      image = "docker.io/khairul169/garage-webui:1.0.9";
      extraOptions = [ "--network=host" ];
      environmentFiles = [ config.age.secrets."garage-webui.env".path ];
    };

    # Pastikan user dan group sistem garage dibuat
    users.users.garage = {
      isSystemUser = true;
      group = "garage";
      home = "/var/lib/garage";
      createHome = true;
    };
    users.groups.garage = { };

    # Pastikan direktori storage & meta dibuat dengan permission privat
    systemd.tmpfiles.rules = [
      "d /var/lib/garage 0750 garage garage -"
      "d ${metaLocation} 0750 garage garage -"
      "d ${storageLocation} 0750 garage garage -"
    ];

    # Berikan akses ke user admin agar bisa menjalankan CLI garage tanpa sudo
    users.users.admin.extraGroups = [ "garage" ];

    # Nonaktifkan DynamicUser agar menggunakan user/group garage yang konsisten
    # dan pastikan HDD (/data) sudah ter-mount sebelum Garage dijalankan
    systemd.services.garage = {
      serviceConfig = {
        DynamicUser = lib.mkForce false;
        User = "garage";
        Group = "garage";
        StateDirectoryMode = "0750";
      };
      unitConfig.RequiresMountsFor = storageLocation;
    };
  };
}
