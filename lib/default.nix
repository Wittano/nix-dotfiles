{ lib, system, inputs, pkgs, unstable, pkgs2605, ... }:
with lib;
let
  secretDir = ./../secrets;
in
attrsets.mapAttrs'
  (n: v: {
    name = strings.removeSuffix ".nix" n;
    value = import (./. + "/${n}") { inherit lib pkgs unstable inputs system secretDir pkgs2605; };
  })
  (builtins.readDir ./.)
