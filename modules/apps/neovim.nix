{
  lib,
  colors,
  pkgs,

  inputs,
  ...
}@args:
lib.mkModule args "ioga.apps.neovim" {
  config =
    { cfg }:
    {
      nixpkgs.overlays = [
        inputs.neovim.overlays.default
      ];
      environment.systemPackages = with pkgs; [
        inputs.neovim.packages.${pkgs.stdenv.hostPlatform.system}.neovim

        pkgs.lazygit
        pkgs.ripgrep
      ];

      home.persist.directories = [
        ".nvim"
        ".local/share/nvim"
      ];

      home.configFiles."base16.lua".text = ''
        return {
          base00 = "#${colors.base00}",
          base01 = "#${colors.base01}",
          base02 = "#${colors.base02}",
          base03 = "#${colors.base03}",
          base04 = "#${colors.base04}",
          base05 = "#${colors.base05}",
          base06 = "#${colors.base06}",
          base07 = "#${colors.base07}",
          base08 = "#${colors.base08}",
          base09 = "#${colors.base09}",
          base0A = "#${colors.base0A}",
          base0B = "#${colors.base0B}",
          base0C = "#${colors.base0C}",
          base0D = "#${colors.base0D}",
          base0E = "#${colors.base0E}",
          base0F = "#${colors.base0F}",
        }
      '';
    };
}
