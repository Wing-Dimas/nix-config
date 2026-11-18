{ config, ... }:

{
  services.tailscale.enable = true;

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
