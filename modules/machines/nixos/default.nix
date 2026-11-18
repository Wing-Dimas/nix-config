{
  lib,
  self,
  inputs,
  ...
}:
let
  entries = builtins.attrNames (builtins.readDir ./.);
  configs = builtins.filter (dir: builtins.pathExists (./. + "/${dir}/configuration.nix")) entries;
  homeManagerCfg = userPackages: extraImports: {
    home-manager.useGlobalPkgs = false;
    home-manager.extraSpecialArgs = {
      inherit (self) inputs;
    };
    home-manager.users.admin.imports = [
      ../../users/admin/dots.nix
    ]
    ++ extraImports;
    home-manager.backupFileExtension = "bak";
    home-manager.useUserPackages = userPackages;
  };
in
{
  flake.nixosConfigurations =
    lib.listToAttrs (
      builtins.map (
        name:
        lib.nameValuePair name (
          self.inputs.nixpkgs.lib.nixosSystem {
            specialArgs = {
              inherit (self) inputs;
              inherit self;
            };

            modules = [
              self.inputs.home-manager.nixosModules.home-manager
              self.inputs.agenix.nixosModules.default
              (./. + "/_common/default.nix")
              (./. + "/${name}/configuration.nix")
              ../../users/admin
              ../../services
              ../../containers/podman.nix
              ../../networking/tailscale.nix
              ../../misc/tg-notify
              ../../misc/motd
              (homeManagerCfg true [ ])
            ];
          }
        )
      ) configs
    );
}
