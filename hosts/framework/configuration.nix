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
    cores = 8;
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
in
{
  imports = [
    inputs.nixos-hardware.nixosModules.framework-12-13th-gen-intel
  ];

  config = lib.mkMerge [
    commonConfig
    {
      users.users.wittano.extraGroups = [
        "wheel"
        "video"
        "render"
      ];

      hardware = {
        bluetooth.wittano.enable = true;
      };

      desktop = {
        mangowc.mode = "laptop";
        bspwm.deviceType = "laptop";
        qtile.profile = "LAPTOP";
      };

      services.xserver.videoDrivers = [ "modesetting" ];

      hardware.graphics = {
        enable = true;
        extraPackages = with pkgs; [
          intel-vaapi-driver
          intel-media-driver
          vpl-gpu-rt
        ];
      };

      environment.sessionVariables = {
        LIBVA_DRIVER_NAME = "iHD"; # Prefer the modern iHD backend
      };

      # May help if FFmpeg/VAAPI/QSV init fails (esp. on Arc with i915):
      hardware.enableRedistributableFirmware = true;
      boot = {
        tmp.useTmpfs = true;
        kernelParams = [ "i915.force_probe=8086:a7a9" ];
      };

      home-manager.users = {
        wittano = mkMerge [
          commonHomeManager
          rec {
            profile.programming.enable = true;
            services.polybar.wittano = {
              profile = "laptop";
              wifiAdapter = "wlp0s20f3";
              monitor = "eDP-1";
            };

            xsession.windowManager.bspwm.monitors = {
              "${services.polybar.wittano.monitor}" = [
                "I"
                "II"
                "III"
                "IV"
                "V"
              ];
            };

            home.packages = with pkgs; [
              krita
            ];

            programs = {
              zed-editor.userSettings = mkIf (config.desktop.labwc.enable || config.desktop.mangowc.enable) {
                ui_font_size = mkForce 18;
                buffer_font_size = mkForce 18;
              };
              feh.wittano.wallpapers = [
                ./../../home-manager/wallpapers/6.jpg
              ];
              waybar.wittano.mode = "laptop";
              virutal-keyboard.enable = true;
              spotify.enable = true;
              feishin.enable = true;
              discord.wittano = {
                enable = true;
                enableAutostart = true;
                type = "discord";
              };
              wireguard.enable = true;
              fish = {
                completions.mirrorOutput = strings.optionalString config.services.xserver.enable ''
                  for output in (find /sys/devices -name "edid" | cut -f 8 -d '/' | cut -f 2- -d '-');
                    complete -c mirrorOutput -f -a "$output"
                  end
                '';
                functions.mirrorOutput =
                  if config.services.xserver.enable then
                    "xrandr --output $argv[1] --same-as eDP-1"
                  else
                    "nix run nixpkgs#wl-mirror -- -F eDP-1";
              };
            };
          }
        ];
      };

      hardware = {
        virtualization.wittano = {
          enable = true;
          enableExternalStorage = true;
          enableBtrfsStorage = true;
        };
      };

      virtualisation = {
        docker.wittano.enable = true;
      };

      services = {
        ly.wittano.enable = true;
        printers.wittano.enable = true;
        tlp = {
          enable = true;
          settings = {
            TLP_DEFAULT_MODE = "BAT1";
            TLP_PERSISTENT_DEFAULT = 1;
            START_CHARGE_THRESH_BAT1 = 15;
            STOP_CHARGE_THRESH_BAT0 = 80;
          };
        };
      };

      programs = {
        obs-studio.wittano.enable = true;
        alock.wallpaper = ./../../home-manager/wallpapers/two-sides.png;
        video-edititng.enable = true;
        nh.wittano.enable = true;
        mihoyo = {
          enable = true;
          games = [
            "honkai-railway"
          ];
        };
      };
    }
  ];
}
