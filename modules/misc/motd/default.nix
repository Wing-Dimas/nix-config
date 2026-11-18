{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.misc.motd;

  motd = pkgs.writeShellApplication {
    name = "motd";
    excludeShellChecks = [
      "SC1091"
    ];
    runtimeInputs = [
      pkgs.coreutils
      pkgs.gawk
      pkgs.gnused
      pkgs.gnugrep
      pkgs.systemd
      pkgs.iproute2
    ];
    text = ''
      RED="\e[31m"
      GREEN="\e[32m"
      YELLOW="\e[33m"
      BOLD="\e[1m"
      ENDCOLOR="\e[0m"

      if [ -f /etc/os-release ]; then
        # shellcheck disable=SC1091
        . /etc/os-release
      fi

      LOAD1=$(awk '{print $1}' /proc/loadavg)
      LOAD5=$(awk '{print $2}' /proc/loadavg)
      LOAD15=$(awk '{print $3}' /proc/loadavg)

      MEMORY=$(free -m | awk 'NR==2{printf "%s/%sMB (%.2f%%)", $3,$2,$3*100 / $2}')

      uptime_sec=$(cut -f1 -d. /proc/uptime)
      upDays=$((uptime_sec / 86400))
      upHours=$(( (uptime_sec % 86400) / 3600 ))
      upMins=$(( (uptime_sec % 3600) / 60 ))
      upSecs=$(( uptime_sec % 60 ))

      NETDEV=$(ip -o route get 8.8.8.8 2>/dev/null | cut -f 5 -d " " || true)
      NETIP=""
      if [ -n "$NETDEV" ]; then
        NETIP=$(ip -4 addr show "$NETDEV" 2>/dev/null | grep -oP '(?<=inet\s)\d+(\.\d+){3}' | head -n 1 || true)
      fi

      printf "%bWelcome to %s!%b\n\n" "$BOLD" "$(hostname)" "$ENDCOLOR"

      if [ -n "$NETDEV" ] && [ -n "$NETIP" ]; then
        printf "%b  * %-20s%b %s (%s)\n" "$BOLD" "IPv4 address" "$ENDCOLOR" "$NETIP" "$NETDEV"
      fi
      printf "%b  * %-20s%b %s\n" "$BOLD" "Release" "$ENDCOLOR" "''${PRETTY_NAME:-Linux}"
      printf "%b  * %-20s%b %s\n" "$BOLD" "Kernel" "$ENDCOLOR" "$(uname -rs)"
      printf "\n"
      printf "%b  * %-20s%b %s, %s, %s (1, 5, 15 min)\n" "$BOLD" "CPU usage" "$ENDCOLOR" "$LOAD1" "$LOAD5" "$LOAD15"
      printf "%b  * %-20s%b %s\n" "$BOLD" "Memory" "$ENDCOLOR" "$MEMORY"
      printf "%b  * %-20s%b %s days %s hours %s mins %s secs\n" "$BOLD" "System uptime" "$ENDCOLOR" "$upDays" "$upHours" "$upMins" "$upSecs"

      printf "\n%bService status:%b\n" "$BOLD" "$ENDCOLOR"

      check_service() {
        local display_name="$1"
        local unit_name="$2"
        local status
        status=$(systemctl is-active "$unit_name" 2>/dev/null || true)
        if [ "$status" = "active" ]; then
          printf "  %b•%b %-35s %b[active]%b\n" "$GREEN" "$ENDCOLOR" "$display_name" "$GREEN" "$ENDCOLOR"
        elif [ "$status" = "failed" ]; then
          printf "  %b•%b %-35s %b[failed]%b\n" "$RED" "$ENDCOLOR" "$display_name" "$RED" "$ENDCOLOR"
        else
          printf "  %b•%b %-35s %b[%s]%b\n" "$YELLOW" "$ENDCOLOR" "$display_name" "$YELLOW" "''${status:-unknown}" "$ENDCOLOR"
        fi
      }

      ${lib.strings.concatStringsSep "\n" (
        lib.mapAttrsToList (name: unit: "check_service \"${name}\" \"${unit}\"") cfg.services
      )}
    '';
  };
in
{
  options.misc.motd = {
    enable = lib.mkEnableOption "system MOTD greeting";
    services = lib.mkOption {
      type = lib.types.attrsOf lib.types.str;
      default = {
        "adguardhome" = "adguardhome";
        "caddy" = "caddy";
        "cloudflared" = "cloudflared-tunnel-273dfe14-7a38-4354-9cd5-043a42315047";
        "immich-server" = "immich-server";
        "jellyfin" = "jellyfin";
        "navidrome" = "navidrome";
        "postgresql" = "postgresql";
        "redis" = "redis";
        "tailscaled" = "tailscaled";
      };
      description = "Attribute set of display names to systemd unit names to monitor";
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages = [ motd ];
  };
}
