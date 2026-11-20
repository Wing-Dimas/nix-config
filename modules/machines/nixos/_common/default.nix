{
  config,
  lib,
  pkgs,
  ...
}:

{
  system.stateVersion = "26.05";

  # Nix daemon and flakes configuration
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    auto-optimise-store = true;
    extra-substituters = [
      "https://pi.cachix.org"
    ];
    extra-trusted-public-keys = [
      "pi.cachix.org-1:lGeoGJaZ5ZDabuRzkcD5EBTNnDM4HJ1vqeOxlWk1Flk="
    ];
  };

  # Automatic garbage collection
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  # Localization
  time.timeZone = lib.mkDefault "Asia/Jakarta";
  i18n.defaultLocale = lib.mkDefault "en_US.UTF-8";

  # Security & sudo
  security.sudo = {
    enable = lib.mkDefault true;
    wheelNeedsPassword = lib.mkDefault true;
  };

  # SSH daemon
  services.openssh = {
    enable = lib.mkDefault true;
    settings = {
      PermitRootLogin = "no";
      PasswordAuthentication = true;
    };
  };

  # Firewall defaults
  networking.firewall = {
    enable = lib.mkDefault true;
    allowedTCPPorts = [ 22 ];
  };

  # Dynamic linker for binaries (Node, OpenCode, etc.)
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc
      zlib
      openssl
    ];
  };

  # OpenCode env init if exists
  environment.extraInit = ''
    if [ -f /etc/opencode.env ] && [ -r /etc/opencode.env ]; then
      set -a
      . /etc/opencode.env
      set +a
    fi
  '';

  # Essential system utilities
  environment.systemPackages = with pkgs; [
    git
    wget
    vim
    htop
    btop
    tmux
    openssl
    pciutils
    usbutils
    smartmontools
    kitty.terminfo
    fastfetch
    ripgrep
    jq
  ];

  # SSD trim
  services.fstrim.enable = true;

  # Hook critical services to tg-notify on failure
  systemd.services.adguardhome.onFailure = lib.mkIf config.tg-notify.enable [ "tg-notify@%N.service" ];
  systemd.services.caddy.onFailure = lib.mkIf config.tg-notify.enable [ "tg-notify@%N.service" ];
  systemd.services.navidrome.onFailure = lib.mkIf config.tg-notify.enable [ "tg-notify@%N.service" ];
  systemd.services.postgresql.onFailure = lib.mkIf config.tg-notify.enable [ "tg-notify@%N.service" ];
  systemd.services.immich-server.onFailure = lib.mkIf config.tg-notify.enable [ "tg-notify@%N.service" ];
  systemd.services.jellyfin.onFailure = lib.mkIf config.tg-notify.enable [ "tg-notify@%N.service" ];
  systemd.services.samba-smbd.onFailure = lib.mkIf config.tg-notify.enable [ "tg-notify@%N.service" ];
  systemd.services.tailscaled.onFailure = lib.mkIf config.tg-notify.enable [ "tg-notify@%N.service" ];
}
