{
  homelab.baseDomain = "wingdimas.my.id";
  homelab.services = {
    "9router".enable = true;
    omniroute.enable = true;
    adguardhome.enable = true;
    caddy.enable = true;
    cloudflared.enable = true;
    garage.enable = true;
    immich.enable = true;
    jellyfin.enable = true;
    navidrome.enable = true;
    postgresql.enable = true;
    redis.enable = true;
    samba.enable = true;
  };

  homelab.services.homepage = {
    enable = true;
    misc = [
      {
        "9Router" = {
          icon = "openwrt.svg";
          description = "Router Web Interface";
          href = "https://9router.wingdimas.my.id";
          siteMonitor = "https://9router.wingdimas.my.id";
        };
      }
      {
        "AdGuard Home" = {
          icon = "adguard-home.svg";
          description = "Network-wide ad & tracker blocking DNS server";
          href = "http://192.168.1.17:3000";
          siteMonitor = "http://127.0.0.1:3000";
        };
      }
    ];
  };
}
