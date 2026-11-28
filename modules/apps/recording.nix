{
  lib,
  config,
  pkgs,
  ...
}@args:
lib.mkModule args "ioga.apps.recording" {
  config =
    { cfg }:
    {
      # Required for OBS to prompt for permissions to load the virtual camera
      security.polkit.enable = true;

      # Use the NixOS module instead of adding obs-studio to systemPackages
      programs.obs-studio = {
        enable = true;
        enableVirtualCamera = true;
        plugins = with pkgs.obs-studio-plugins; [
          wlrobs
        ];
      };

      environment.systemPackages = with pkgs; [
        inkscape
        audacity
      ];
    };
}
