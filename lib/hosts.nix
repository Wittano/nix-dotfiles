{ lib, system, unstable, master, inputs, secretDir, pkgs2605, ... }:
{
  mkHost = hostname: desktop:
    let
      nixpkgsConfig = { pkgs, ... }: {
        nixpkgs = {
          overlays =
            let
              overlay = import ./../overlays.nix { inherit lib pkgs; };
            in
            inputs.xmonad-contrib.overlays ++ overlay;
          config = {
            allowBroken = false;
            allowUnfree = true;
          };
        };
      };
    in
    inputs.nixpkgs.lib.nixosSystem rec {
      inherit system;

      specialArgs = {
        inherit unstable lib inputs system hostname secretDir master desktop pkgs2605;
        templateDir = ./../templates;
      };

      modules =
        [
          ./../hosts/${hostname}/configuration.nix

          inputs.catppuccin.nixosModules.catppuccin
          inputs.home-manager.nixosModules.home-manager
          inputs.agenix.nixosModules.default

          ../nixos

          nixpkgsConfig
        ];
    };
}
