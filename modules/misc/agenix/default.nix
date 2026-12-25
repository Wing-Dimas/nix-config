{
  config,
  inputs,
  lib,
  ...
}:
let
  dir = inputs.secrets or ../../../secrets;
in
{
  age.secrets = {
    "cloudflared.json" = lib.mkIf config.services.cloudflared.enable {
      file = "${dir}/cloudflared.json.age";
      owner = "root";
      group = "root";
      mode = "0400";
    };
    "garage.env" = lib.mkIf config.services.garage.enable {
      file = "${dir}/garage.env.age";
      owner = "garage";
      group = "garage";
      mode = "0440";
    };
    "garage-webui.env" = lib.mkIf config.homelab.services.garage.enable {
      file = "${dir}/garage-webui.env.age";
      mode = "0400";
    };
    "redis-password" =
      lib.mkIf
        (
          (config.services.redis.servers."".enable or false)
          && builtins.pathExists "${dir}/redis-password.age"
        )
        {
          file = "${dir}/redis-password.age";
          owner = config.services.redis.servers."".user;
          mode = "0400";
        };
    "tg-notify.env" = lib.mkIf config.tg-notify.enable {
      file = "${dir}/tg-notify.env.age";
      group = "wheel";
      mode = "0440";
    };
    "tailscaleAuthKey" =
      lib.mkIf (config.services.tailscale.enable && builtins.pathExists "${dir}/tailscaleAuthKey.age")
        {
          file = "${dir}/tailscaleAuthKey.age";
          mode = "0400";
        };
    "9router.env" =
      lib.mkIf (config.homelab.services."9router".enable && builtins.pathExists "${dir}/9router.env.age")
        {
          file = "${dir}/9router.env.age";
          mode = "0400";
        };
    "omniroute.env" = lib.mkIf config.homelab.services.omniroute.enable {
      file = "${dir}/omniroute.env.age";
      mode = "0400";
    };
    "qdrant.env" = lib.mkIf config.homelab.services.qdrant.enable {
      file = "${dir}/qdrant.env.age";
      mode = "0400";
    };
  };
}
