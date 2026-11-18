{ lib, ... }:

{
  options.homelab = {
    baseDomain = lib.mkOption {
      type = lib.types.str;
      default = "wingdimas.my.id";
      description = "Base domain name for homelab services";
    };
  };

  imports = [
    ./adguardhome
    ./caddy
    ./cloudflared
    ./garage
    ./homepage
    ./immich
    ./jellyfin
    ./navidrome
    ./postgresql
    ./redis
    ./samba
  ];
}
