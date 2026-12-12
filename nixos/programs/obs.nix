{
  config,
  lib,
  pkgs,
  ...
}:
with lib;
let
  waylandPlugins = lists.optionals (!config.services.xserver.enable) [
    pkgs.obs-studio-plugins.wlrobs
  ];

  defaultPlugins = with pkgs.obs-studio-plugins; [
    obs-markdown
    obs-source-record
    obs-plugin-countdown
  ];
in
{
  options.programs.obs-studio.wittano.enable = mkEnableOption "osb-studio with plugins";

  config = mkIf config.programs.obs-studio.wittano.enable {
    home-manager.users.wittano.home.packages = lists.optional (!config.desktop.gnome.enable) [ pkgs.arandr ];

    programs.obs-studio = {
      enable = true;
      enableVirtualCamera = config.programs.droidcam.enable;
      plugins = waylandPlugins ++ defaultPlugins;
    };
  };
}
