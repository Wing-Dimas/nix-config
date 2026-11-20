{ ... }:

{
  services.adguardhome = {
    enable = true;
    mutableSettings = true;
    settings = {
      http.address = "0.0.0.0:3000";
    };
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
}
