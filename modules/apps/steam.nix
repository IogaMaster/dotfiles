{
  lib,
  config,
  pkgs,
  ...
}@args:
lib.mkModule args "ioga.apps.steam" {
  config =
    { cfg }:
    {
      programs = {
        steam = {
          enable = true;
          remotePlay.openFirewall = true;
          gamescopeSession.enable = true;
          extraCompatPackages = with pkgs; [
            steamtinkerlaunch
          ];
        };
        gamemode.enable = true;
      };
      environment = {
        systemPackages = [
          pkgs.steam
          pkgs.mangohud
          pkgs.protonup-ng
        ];
      };
      home.persist.directories = [
        ".local/share/Steam"
        ".steam"

        ".local/share/Terraria"
        ".config/aseprite"
      ];
    };
}
