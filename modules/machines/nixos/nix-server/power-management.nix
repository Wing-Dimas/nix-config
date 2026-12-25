{ config, pkgs, ... }:

{
  # Blank the local console after one minute without suspending the server.
  boot.kernelParams = [ "consoleblank=60" ];

  # Allow runtime suspend only for the Atheros AR9287, not the Ethernet NIC.
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="pci", ATTR{vendor}=="0x168c", ATTR{device}=="0x002e", TEST=="power/control", ATTR{power/control}="auto"
  '';

  environment.systemPackages = with pkgs; [
    powertop
    config.boot.kernelPackages.turbostat
    hdparm
  ];
}
