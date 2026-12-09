{
  config,
  pkgs,
  lib,
  ...
}:
with lib;
let
  fehPkgs = pkgs.feh;
  fehBin = meta.getExe fehPkgs;

  rollWallpaper = pkgs.writeShellApplication {
    name = "rollWallpaper";
    runtimeInputs = [ fehPkgs ];
    text = "feh --bg-fill --randomize ${./wallpapers} --bg-fill --randomize ${./wallpapers}";
  };

  selectedWallpaperArgs =
    config.programs.feh.wittano.wallpapers
    |> map (x: "--bg-fill ${toString x}")
    |> concatStringsSep " ";
  selectedWallpapers = "${fehBin} ${selectedWallpaperArgs}";

  isFixedWallpapers = (builtins.length config.programs.feh.wittano.wallpapers) > 0;

  autostartPrograms = lists.optional isFixedWallpapers selectedWallpapers;
in
{
  options.programs.feh.wittano = {
    enable = mkEnableOption "Enable custom feh config";
    wallpapers = mkOption {
      description = "Selected wallpaper";
      type = types.listOf types.path;
      default = [ ];
    };
  };

  config = mkIf config.programs.feh.wittano.enable {
    programs.feh.enable = true;

    desktop.autostart.programs =
      if isFixedWallpapers then autostartPrograms else [ (meta.getExe rollWallpaper) ] ;

    home.packages = [ rollWallpaper ];
  };
}
