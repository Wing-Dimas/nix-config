{ config, lib, ... }:
{
  options.homelab.services.pihole = {
    enable = lib.mkEnableOption "Pi-hole";
    url = lib.mkOption {
      type = lib.types.str;
      default = "pihole.${config.homelab.baseDomain}";
    };
    homepage.name = lib.mkOption {
      type = lib.types.str;
      default = "Pi-hole";
    };
    homepage.description = lib.mkOption {
      type = lib.types.str;
      default = "Network-wide ad & tracker blocking DNS server";
    };
    homepage.icon = lib.mkOption {
      type = lib.types.str;
      default = "pi-hole.svg";
    };
    homepage.category = lib.mkOption {
      type = lib.types.str;
      default = "Services";
    };
  };

  config = lib.mkIf config.homelab.services.pihole.enable {
    services.pihole-ftl = {
      enable = true;
      settings = {
        dns = {
          upstreams = [
            "1.1.1.1"
            "9.9.9.9"
          ];
          listeningMode = "all";
        };
      };
      lists = [
        {
          url = "https://raw.githubusercontent.com/StevenBlack/hosts/master/hosts";
          type = "block";
          enabled = true;
          description = "StevenBlack unified hosts";
        }
        {
          url = "https://cdn.jsdelivr.net/gh/hagezi/dns-blocklists@latest/adblock/pro.txt";
          type = "block";
          enabled = true;
          description = "HaGeZi Multi PRO";
        }
      ];
    };

    services.pihole-web = {
      enable = true;
      ports = [ "3000" ];
    };

    # Buka port DNS (53) dan Web Dashboard (3000) untuk jaringan lokal
    networking.firewall = {
      allowedTCPPorts = [
        53
        3000
      ];
      allowedUDPPorts = [
        53
      ];
    };
  };
}
