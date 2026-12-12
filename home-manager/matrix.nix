{
  lib,
  config,
  inputs,
  ...
}:
with lib;
{
  options.programs.matrix = {
    enable = mkEnableOption "matrix";
    enableAutostart = mkEnableOption "matrix on autostart";
  };

  imports = [
    inputs.lighting-matrix.homeManagerModules.lightning-matrix-client
  ];

  config = mkIf config.programs.matrix.enable {
    lightning-matrix-client.enable = true;

    desktop.autostart.programs = mkIf config.programs.matrix.enableAutostart [
      (meta.getExe config.lightning-matrix-client.package)
    ];
  };
}
