{ config, lib, modulesPath, ... }:

{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
    ./homelab.nix
    ./power-management.nix
  ];

  tg-notify.enable = true;
  misc.motd.enable = true;

  # Hostname
  networking.hostName = "nix-server";

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  boot.initrd.availableKernelModules = [ "ehci_pci" "ahci" "xhci_pci" "usbhid" "usb_storage" "sd_mod" "sdhci_pci" ];
  boot.kernelModules = [ "kvm-intel" ];
  # The headless server does not use the NVIDIA GT 540M or Bluetooth.
  hardware.bluetooth.enable = false;
  boot.blacklistedKernelModules = [ "nouveau" "btusb" ];

  systemd.services.disable-dgpu = {
    description = "Remove unused NVIDIA GT 540M from PCI bus";
    wantedBy = [ "multi-user.target" ];
    after = [ "systemd-modules-load.service" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
    };
    script = ''
      dev=/sys/bus/pci/devices/0000:01:00.0
      if [ -r "$dev/vendor" ] && [ "$(cat "$dev/vendor")" = "0x10de" ]; then
        echo 1 > "$dev/remove"
      fi
    '';
  };

  fileSystems."/" = {
    device = "/dev/disk/by-uuid/24f303f3-7bad-4444-9f43-24b44f22bb4d";
    fsType = "ext4";
  };
  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/2E83-5496";
    fsType = "vfat";
    options = [ "fmask=0077" "dmask=0077" ];
  };
  swapDevices = [ { device = "/dev/disk/by-uuid/20112d42-e847-498d-9cec-c46c8f719e65"; } ];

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

}
