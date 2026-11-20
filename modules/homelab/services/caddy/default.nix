{ ... }:

{
  services.caddy = {
    enable = true;

    configFile = ./Caddyfile;

    # Tidak membuka port publik melalui firewall.
    openFirewall = false;
  };
}
