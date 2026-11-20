{ pkgs, ... }:

{
  virtualisation.oci-containers.backend = "podman";
  virtualisation.podman = {
    enable = true;

    # Membuat command docker menjadi symlink ke Podman
    dockerCompat = true;
  };

  environment.systemPackages = with pkgs; [
    docker-compose
  ];
}
