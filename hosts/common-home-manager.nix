{
  inputs,
  systemVersion,
  pkgs,
  accent ? "pink",
  flavor ? "latte",
  desktopName,
  ...
}:
{
  imports = [
    inputs.catppuccin.homeModules.catppuccin
    inputs.nixvim.homeModules.nixvim
    ./../home-manager
  ];

  home = {
    stateVersion = systemVersion;
    packages = with pkgs; [
      # Utils
      textsnatcher # Text extractor
      picard # MP3 metadata

      # Folder Dialog menu
      zenity

      # Web browser
      firefox

      # Utils
      eog # Image viewer
      libreoffice # Office staff

      # Apps
      keepassxc # Password manager
    ];
  };

  programs = {
    matrix.enable = true;
    joplin.enable = true;
    nemo.enable = true;
    thunderbird.wittano.enable = true;
    file-roller.enable = true;
    git.wittano.enable = true;
    btop.enable = true;
    ghostty.wittano.enable = true;
    vivaldi.wittano.enable = true;
    signal = {
      enable = true;
      enableAutostart = true;
    };
    telegram = {
      enable = true;
      enableAutostart = true;
    };
    fish = {
      wittano = {
        enable = true;
        enableDirenv = true;
      };
      shellAliases.open = "xdg-open";
    };
    rofi.wittano = {
      inherit desktopName;

      enable = true;
    };
    mpv.enable = true;
  };

  qt.wittano.enable = true;
  gtk.wittano.enable = true;

  catppuccin = {
    inherit accent flavor;

    enable = true;
    cache.enable = true;
  };

  services.dunst.wittano.enable = true;

  desktop.autostart.enable = true;
}
