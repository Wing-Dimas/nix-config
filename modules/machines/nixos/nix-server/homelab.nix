{
  homelab.baseDomain = "wingdimas.my.id";
  homelab.services = {
    "9router".enable = true;
    omniroute.enable = true;
    pihole.enable = true;
    bkn.enable = true;
    caddy.enable = true;
    cloudflared.enable = true;
    garage.enable = true;
    immich.enable = true;
    jellyfin.enable = true;
    navidrome.enable = true;
    postgresql.enable = true;
    qdrant.enable = true;
    redis.enable = true;
    samba.enable = true;
  };

  homelab.services.homepage.enable = true;
}
