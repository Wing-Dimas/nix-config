{
  lib,
  pkgs,
  ...
}:

{
  nixpkgs.config.allowUnfreePredicate =
    pkg: builtins.elem (lib.getName pkg) [ "antigravity-cli" ];

  home.packages = with pkgs; [
    antigravity-cli
  ];

  home.sessionVariables = {
    # The nix store is read-only, so the binary must not try to self-update.
    AGY_CLI_DISABLE_AUTO_UPDATE = "true";
  };
}
