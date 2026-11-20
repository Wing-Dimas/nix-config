{ config, lib, ... }:

{
  services.tailscale.enable = true;

  services.tailscale.authKeyFile =
    lib.mkIf (config.age.secrets ? tailscaleAuthKey)
      config.age.secrets.tailscaleAuthKey.path;

  networking.firewall = {
    # Izinkan perangkat dalam Tailnet mengakses layanan di server.
    trustedInterfaces = [
      config.services.tailscale.interfaceName
    ];

    # Izinkan koneksi UDP Tailscale.
    allowedUDPPorts = [
      config.services.tailscale.port
    ];
  };
}
