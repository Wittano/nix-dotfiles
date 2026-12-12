{
  description = "Wittano NixOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs2605.url = "github:NixOS/nixpkgs/nixos-26.05";
    expert-ls.url = "github:elixir-lang/expert";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    determinate = {
      url = "https://flakehub.com/f/DeterminateSystems/determinate/*";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mangowm = {
      url = "github:mangowm/mango";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    aagl = {
      url = "github:ezKEa/aagl-gtk-on-nix/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixvim.url = "github:nix-community/nixvim/nixos-26.11";
    honkai-railway-grub-theme.url = "github:voidlhf/StarRailGrubThemes";
    catppuccin = {
      url = "github:catppuccin/nix/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    catppuccin-dunst = {
      url = "github:catppuccin/dunst";
      flake = false;
    };
    xmonad-contrib.url = "github:xmonad/xmonad-contrib";
    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-hardware = {
      url = "github:NixOS/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    lighting-matrix = {
      url = "github:lightning-matrix/lightning";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      ...
    }@inputs:
    let
      system = "x86_64-linux";

      mkPkgs =
        p:
        import p {
          inherit system;

          config.allowUnfree = true;
          overlays = import ./overlays.nix {
            inherit lib;
            pkgs = p;
          };
        };

      pkgs = mkPkgs inputs.nixpkgs;
      pkgs2605 = mkPkgs inputs.nixpkgs2605;
      unstable = mkPkgs inputs.nixpkgs-unstable;

      lib = nixpkgs.lib.extend (
        sefl: super: {
          inherit (home-manager.lib) hm;

          my = import ./lib {
            inherit
              lib
              pkgs
              pkgs2605
              system
              inputs
              unstable
              ;
          };
        }
      );
    in
    {
      nixosConfigurations = {
        pc-xmonad = lib.my.hosts.mkHost "pc" "xmonad";
        pc-openbox = lib.my.hosts.mkHost "pc" "openbox";
        pc-qtile = lib.my.hosts.mkHost "pc" "qtile";
        pc-labwc = lib.my.hosts.mkHost "pc" "labwc";
        pc-bspwm = lib.my.hosts.mkHost "pc" "bspwm";
        pc-mangowc = lib.my.hosts.mkHost "pc" "mangowc";
        pc-gnome = lib.my.hosts.mkHost "pc" "gnome";

        framework-xmonad = lib.my.hosts.mkHost "framework" "xmonad";
        framework-openbox = lib.my.hosts.mkHost "framework" "openbox";
        framework-qtile = lib.my.hosts.mkHost "framework" "qtile";
        framework-labwc = lib.my.hosts.mkHost "framework" "labwc";
        framework-bspwm = lib.my.hosts.mkHost "framework" "bspwm";
        framework-mangowc = lib.my.hosts.mkHost "framework" "mangowc";
        framework-gnome = lib.my.hosts.mkHost "framework" "gnome";

        stepps-xmonad = lib.my.hosts.mkHost "stepps" "xmonad";
        stepps-openbox = lib.my.hosts.mkHost "stepps" "openbox";
        stepps-qtile = lib.my.hosts.mkHost "stepps" "qtile";
        stepps-labwc = lib.my.hosts.mkHost "stepps" "labwc";
        stepps-bspwm = lib.my.hosts.mkHost "stepps" "bspwm";
        stepps-mangowc = lib.my.hosts.mkHost "stepps" "mangowc";
        stepps-gnome = lib.my.hosts.mkHost "stepps" "gnome";
      };
      packages.${system} = {
        default = pkgs.callPackage ./pkgs { };
        inherit pkgs;
      };
      devShells.${system}.default = unstable.callPackage ./shell.nix { };
      templates = import ./templates.nix { inherit lib; };
    };
}
