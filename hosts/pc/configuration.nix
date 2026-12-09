{
  config,
  lib,
  pkgs,
  hostname,
  inputs,
  secretDir,
  unstable,
  master,
  desktop ? "xmonad",
  ...
}:
with lib;
let
  commonConfig = import ../common.nix {
    inherit
      lib
      secretDir
      master
      pkgs
      hostname
      inputs
      unstable
      config
      ;
    desktopName = desktop;
    cores = 24;
  };
  commonHomeManager = import ../common-home-manager.nix {
    inherit
      inputs
      pkgs
      master
      unstable
      ;
    systemVersion = config.system.stateVersion;
    desktopName = desktop;
    inherit (config.catppuccin) accent;
    inherit (config.catppuccin) flavor;
  };

  enableAutostart = {
    enable = true;
    enableAutostart = true;
  };

  inherit (pkgs) remmina; # VNC client
in
{
  imports = [
    inputs.determinate.nixosModules.default
    inputs.nix-index-database.nixosModules.default
  ];

  config = lib.mkMerge [
    commonConfig
    {
      nix.extraOptions = "experimental-features = nix-command flakes pipe-operators parallel-eval";

      environment.systemPackages = with pkgs; [
        keymapp
        wally-cli
      ];
      boot.tmp.useTmpfs = true;

      users.users.wittano.extraGroups = [ "wheel" ];

      hardware = {
        trackpoint.emulateWheel = true;
        keyboard.zsa.enable = true;
        virtualization.wittano = {
          enable = true;
          enableWindowsVM = true;
          enableExternalStorage = true;
        };
        amd.enable = true; # AMD GPU
        nfs-client.enable = true; # Local network NFS server
        samba.wittano.mountAsSystem = true;
        bluetooth.wittano.enable = true;
      };

      programs = {
        kdeconnect.enable = true;
        video-edititng.enable = true;
      };

      desktop = {
        mangowc.mode = "pc";
        bspwm.deviceType = "pc";
        qtile.profile = "PC";
      };

      home-manager.users = {
        wittano = mkMerge [
          commonHomeManager
          {
            xsession.windowManager.bspwm.monitors = {
              "HDMI-A-0" = [
                "I"
                "II"
                "III"
              ];
              "HDMI-A-1" = [
                "IV"
                "V"
              ];
            };
            services.polybar.wittano = {
              profile = "wittano";
              monitor = "HDMI-A-0";
            };
            systemd.user.tmpfiles.rules = [
              "d /home/wittano/Downloads 0755 wittano users 7d"
            ];
            profile.programming.enable = true;
            home.packages = with pkgs; [
              remmina
              krita
              inkscape # Vector images editor
              xournalpp # Handwritten notebook
              wget-2-zim # Download website to ZIM file
            ];

            programs = {
              zed-editor.userSettings = {
                ui_font_size = mkForce 16;
                buffer_font_size = mkForce 18;
              };
              discord.wittano = {
                enable = !config.desktop.labwc.enable;
                enableAutostart = false;
                type = "discord";
              };
              vivaldi.wittano.enableAutostart = true;
              pomodoro.enable = true;
              games.enable = true;
              feh.wittano.wallpapers = [
                ./../../home-manager/wallpapers/66.jpg
                ./../../home-manager/wallpapers/gundam.png
              ];
            };
          }
        ];
      };

      programs = {
        obs-studio.wittano.enable = true;
        nh.wittano.enable = true;
        ffmpeg.enable = true;
        steam.wittano = enableAutostart // {
          disk.enable = true;
        };
        mihoyo = {
          enable = true;
          games = [ "honkai-railway" ];
        };
      };

      services = {
        teamviewer.wittano.enable = true;
        printers.wittano.enableBrother = true;
        backup.enable = true;
        displayManager.sddm.wittano.enable = true;
        backup.path = "sftp:backup:/mnt/hdd/backup/nixos";
        xserver = {
          enable = true;
          exportConfiguration = true;
          wacom.wittano.enable = true;
          xrandrHeads = [
            {
              output = "HDMI-A-1";
              monitorConfig = ''
                Option "Rotate" "right"
                Option "PreferredMode" "1920x1080"
              '';
            }
            {
              primary = true;
              output = "HDMI-A-0";
              monitorConfig = ''
                Option "PreferredMode" "1920x1080"
              '';
            }
          ];
        };
        boinc.wittano.enable = true;
      };
    }
  ];
}
