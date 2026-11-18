{ ... }:

{
  imports = [
    ./hardware-configuration.nix
  ];

  # Hostname
  networking.hostName = "nix-server";

  # EFI Boot loader
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  boot.loader.timeout = 3;

  # Networking
  networking.networkmanager.enable = true;
  networking.useDHCP = false;

  # Secondary data drive mount
  fileSystems."/data" = {
    device = "/dev/disk/by-uuid/8fb2d769-dfa4-4b3c-9864-a9887604d34a";
    fsType = "ext4";
  };

  # Power & lid behavior for headless / server use
  services.logind.settings.Login = {
    HandleLidSwitch = "ignore";
    HandleLidSwitchExternalPower = "ignore";
    HandleLidSwitchDocked = "ignore";
  };

  # Homepage Dashboard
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
