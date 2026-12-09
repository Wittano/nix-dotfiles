{ lib, system, inputs, pkgs, unstable, master, pkgs2605, ... }:
with lib;
let
  secretDir = ./../secrets;
in
attrsets.mapAttrs'
  (n: v: {
    name = strings.removeSuffix ".nix" n;
    value = import (./. + "/${n}") { inherit lib pkgs unstable inputs system secretDir master pkgs2605; };
  })
  (builtins.readDir ./.)
