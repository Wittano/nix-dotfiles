{
  config,
  lib,
  pkgs,
  ...
}:
with lib;
{
  options.desktop.gnome.enable = mkEnableOption "gnome";

  config = mkIf config.desktop.gnome.enable {
    services = {
      ly.wittano.enable = mkForce false;
      displayManager = {
        sddm.wittano.enable = mkForce false;
        gdm.enable = true;
      };
      tlp.enable = mkForce false;
      desktopManager.gnome.enable = true;

      udev.packages = with pkgs; [ gnome-settings-daemon ];
      gnome.gnome-keyring.enable = mkForce false;
    };

    hardware.sensor.iio.enable = true;


    environment = {
      systemPackages = with pkgs; [
        adwaita-icon-theme
        gnomeExtensions.appindicator
      ];
      gnome.excludePackages = with pkgs; [
        atomix # puzzle game
        cheese # webcam tool
        epiphany # web browser
        geary # email reader
        gedit # text editor
        gnome-characters
        gnome-music
        gnome-terminal
        gnome-tour
        hitori # sudoku game
        iagno # go game
        tali # poker game
        totem # video player
        gnome-maps # maps
        gnome-calendar # calendar
        gnome-contacts # contacts
        gnome-notes # notes
        gnome-terminal # terminal
      ];
    };

    programs = {
      nautilus-open-any-terminal.enable = true;
      gnome-terminal.enable = mkForce false;
    };

    home-manager.users.wittano = {
      programs = {
        rofi.wittano.enable = mkForce false;
      };

      services = {
        redshift.wittano.enable = mkForce false;
        wlsunset.wittano.enable = mkForce false;
      };
      dconf = {
        enable = true;
        settings."org/gnome/shell" = {
          enabled-extensions = with pkgs.gnomeExtensions; [
            blur-my-shell.extensionUuid
            gsconnect.extensionUuid
          ];
        };
      };
    };
  };
}
