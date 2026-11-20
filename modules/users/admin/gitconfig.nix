{ config, inputs, lib, ... }:
let
  dir = inputs.secrets or ../../../secrets;
  file = "${dir}/gitIncludes.age";
  available = builtins.pathExists file;
  path = "${config.xdg.configHome}/git/includes";
in
{
  age.secrets.gitIncludes = lib.mkIf available { inherit file path; };
  programs.git = {
    enable = true;
    includes = lib.optional available {
      inherit path;
      condition = "gitdir:~/Workspace/Projects/";
    };
  };
}
