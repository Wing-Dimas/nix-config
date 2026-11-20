{
  config,
  lib,
  ...
}:

let
  dataDir = "/data";
in
{
  options.homelab.services.samba.enable = lib.mkEnableOption "Samba";

  config = lib.mkIf config.homelab.services.samba.enable {
    services.samba = {
      enable = true;
      openFirewall = true;
      settings = {
        global = {
          workgroup = "WORKGROUP";
          "server string" = config.networking.hostName;
          "netbios name" = config.networking.hostName;
          "security" = "user";
          "invalid users" = [ "root" ];
          "guest account" = "nobody";
          "map to guest" = "bad user";
          "passdb backend" = "tdbsam";
        };
        Data = {
          path = dataDir;
          browseable = "yes";
          "read only" = "no";
          "guest ok" = "no";
          "valid users" = "admin";
          "force user" = "admin";
          "force group" = "users";
          "create mask" = "0644";
          "directory mask" = "0755";
          "preserve case" = "yes";
          "short preserve case" = "yes";
          # macOS Finder interoperability and extended attributes
          "vfs objects" = "catia fruit streams_xattr";
          "fruit:aapl" = "yes";
        };
      };
    };

    # Windows Network discovery (WSDD)
    services.samba-wsdd = {
      enable = true;
      openFirewall = true;
    };

    # Apple / mDNS discovery
    services.avahi = {
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
      settings.publish = {
        disable-publishing = false;
        disable-user-service-publishing = false;
        publish-addresses = true;
        publish-domain = true;
      };
      extraServiceFiles = {
        smb = ''
          <?xml version="1.0" standalone='no'?><!--*-nxml-*-->
          <!DOCTYPE service-group SYSTEM "avahi-service.dtd">
          <service-group>
          <name replace-wildcards="yes">%h</name>
          <service>
          <type>_smb._tcp</type>
          <port>445</port>
          </service>
          </service-group>
        '';
      };
    };

    # Allow admin:users to write directly to /data root
    systemd.tmpfiles.rules = [
      "d ${dataDir} 0775 admin users -"
    ];

    # Wait until /data partition is mounted
    systemd.services.samba-smbd.unitConfig.RequiresMountsFor = lib.mkForce "/var/lib/samba ${dataDir}";

    # smbpasswd, smbclient, and related cli tools
    environment.systemPackages = [ config.services.samba.package ];
  };
}
