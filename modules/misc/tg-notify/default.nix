{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.tg-notify;
  tg-notify = pkgs.writeShellApplication {
    name = "tg-notify";
    excludeShellChecks = [
      "SC1090"
      "SC1091"
    ];
    runtimeInputs = [
      pkgs.curl
      pkgs.systemd
      pkgs.gnused
      pkgs.coreutils
    ];
    text = ''
      title=""
      message=""

      while [[ $# -gt 0 ]]; do
        case "$1" in
          -t)
            title="$2"
            shift 2
            ;;
          -m)
            message="$2"
            shift 2
            ;;
          *)
            echo "Unknown option $1"
            exit 1
            ;;
        esac
      done

      error_messages=(
        "Permanent errors have been detected"
        "UNAVAIL"
        "devices are faulted"
        "DEGRADED"
        "unrecoverable error"
      )

      hostname=$(hostnamectl hostname)
      if [[ "$title" =~ service ]]; then
        final_title="❌ Service $title failed on $hostname"
        raw_message=$(journalctl --unit="$title" -n 20 --no-pager | head -c 3500)
      else
        emoji="✅"
        for i in "''${error_messages[@]}"; do
          if [[ "$message" == *"$i"* ]]; then
            emoji="❌"
            break
          fi
        done
        final_title="$emoji $title on $hostname"
        raw_message="$message"
      fi

      escaped_message=$(printf '%s' "$raw_message" | sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g')

      text="<b>$final_title</b>

<code>$escaped_message</code>"

      if [ -z "''${API_KEY:-}" ] || [ -z "''${CHANNEL_ID:-}" ]; then
        if [ -r "${cfg.credentialsFile}" ]; then
          # shellcheck disable=SC1090
          . "${cfg.credentialsFile}"
        elif [ -r "/etc/tg-notify.env" ]; then
          # shellcheck disable=SC1091
          . "/etc/tg-notify.env"
        elif [ -r "/home/admin/.config/tg-notify.env" ]; then
          # shellcheck disable=SC1091
          . "/home/admin/.config/tg-notify.env"
        fi
      fi

      : "''${API_KEY:?API_KEY is not set}"
      : "''${CHANNEL_ID:?CHANNEL_ID is not set}"

      TOKEN="''${API_KEY#bot}"

      curl --silent --show-error --data "chat_id=$CHANNEL_ID" \
        --data-urlencode "text=$text" \
        --data-urlencode "parse_mode=HTML" \
        "https://api.telegram.org/bot$TOKEN/sendMessage"
    '';
  };
in
{
  options.tg-notify = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Send a Telegram notification on service failure";
    };
    credentialsFile = lib.mkOption {
      type = lib.types.str;
      default = config.age.secrets."tg-notify.env".path;
      description = "Path to a file with the Telegram API key and channel ID";
    };
  };

  config = lib.mkIf cfg.enable {
    age.secrets."tg-notify.env" = {
      file = ../../../secrets/tg-notify.env.age;
      mode = "0440";
      group = "wheel";
    };

    systemd.services."tg-notify@" = {
      description = "Send a Telegram notification on service failure";
      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${lib.getExe tg-notify} -t %i.service";
        EnvironmentFile = "-${cfg.credentialsFile}";
      };
    };
    environment.systemPackages = [ tg-notify ];
  };
}
