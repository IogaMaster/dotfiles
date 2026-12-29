{
  lib,
  colors,
  pkgs,
  inputs,
  config,
  ...
}@args:
lib.mkModule args "ioga.desktop.hyprland" {
  imports = with inputs; [ ];
  config =
    { cfg }:
    {

      nixpkgs.overlays = [
        (final: prev: {
          aquamarine = prev.aquamarine.overrideAttrs (old: {
            patches = (old.patches or [ ]) ++ [
              (final.fetchpatch {
                url = "https://github.com/hyprwm/aquamarine/pull/520.patch";
                hash = "sha256-ECbn+mBIm1baPeWcWYqeC/pECOVZRjJlyLYPCHkKEqw=";
              })
            ];
          });
        })
      ];

      programs.hyprland.enable = true;
      programs.hyprland.withUWSM = true;
      programs.hyprland.xwayland.enable = true;

      xdg.portal = {
        enable = true;
        extraPortals = [ pkgs.xdg-desktop-portal-hyprland ]; # fallback
        config.hyprland.default = [
          "hyprland"
          "gtk"
        ];
      };

      environment.sessionVariables.NIXOS_OZONE_WL = "1"; # Hint electron apps to use wayland

      environment.systemPackages = with pkgs; [
        grim
        slurp
        wayfreeze
        swappy
        imagemagick
        killall
        wl-clipboard
        hypridle
        woomer
        jq

        (writeShellScriptBin "screenshot" ''
          killall wayfreeze
          killall grim
          killall slurp
          sleep .1
          wayfreeze & PID=$!; sleep .1; grim -g "$(slurp)" - | convert - -shave 1x1 PNG:- | wl-copy; kill $PID
        '')

        (writeShellScriptBin "screenshot-edit" ''
          wl-paste | swappy -f -
        '')

        pulseaudio
      ];

      services.xserver.enable = true;

      home.configFiles."wallpapers".source = inputs.prism.packages.prism {
        inherit pkgs;
        wallpapersDir = ../wallpapers;
        colorscheme = inputs.nix-colors.colorSchemes.${config.colors.scheme};
      };

      home.configFiles = {
        "hypr/launch".source = ./launch;
        "hypr/hyprland.lua".source = ./hyprland.lua;
        "hypr/hypridle.conf".source = ./hypridle.conf;
        "hypr/colors.lua" = {
          text = ''
            hl.config({
              general = {
                col = {
                  active_border = {
                    colors = { "rgb(${colors.base0C})", "rgb(${colors.base0D})" },
                    angle = 270,
                  },
                  inactive_border = "rgb(${colors.base00})",
                },
              },
            })
          '';
        };
      };
    };
}
