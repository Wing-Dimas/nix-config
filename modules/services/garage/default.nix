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

  config = {
    age.secrets."garage.env" = {
      file = ../../../secrets/garage.env.age;
      owner = "garage";
      group = "garage";
      mode = "0440";
    };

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

    # Pastikan user dan group sistem garage dibuat
    users.users.garage = {
      isSystemUser = true;
      group = "garage";
      home = "/var/lib/garage";
      createHome = true;
    };
    users.groups.garage = { };

    # Pastikan direktori storage & meta dibuat dengan permission privat
    # Dan salin file secrets garage.env jika belum ada di /etc/garage.env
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
