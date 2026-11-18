{ config, ... }:

{
  age.secrets."cloudflared.json" = {
    file = ../../../secrets/cloudflared.json.age;
    owner = "root";
    group = "root";
    mode = "0400";
  };

  services.cloudflared = {
    enable = true;

    tunnels."273dfe14-7a38-4354-9cd5-043a42315047" = {
      credentialsFile = config.age.secrets."cloudflared.json".path;

      ingress = {
        "wingdimas.my.id" = "http://127.0.0.1:8080";
        "*.wingdimas.my.id" = "http://127.0.0.1:8080";
      };

      default = "http_status:404";
    };
  };
}
