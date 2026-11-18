let
  silverwing = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAILfpvT2ekh0hG5lnFI90h+CjwG32ifP0UdO+xX+DpYiO silverwing@silverwingos";
  nixServer = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJCVAhvGpglEI3b62kqXf4XKKhHUwq8Zvqkv+q+Yjyzc root@nix-server";

  all = [
    silverwing
    nixServer
  ];
in
{
  "secrets/tg-notify.env.age".publicKeys = all;
  "secrets/garage.env.age".publicKeys = all;
  "secrets/cloudflared.json.age".publicKeys = all;
}
