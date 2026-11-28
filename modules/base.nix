{
  lib,
  pkgs,
  inputs,
  ...
}@args:
lib.mkModule args "ioga.base" {
  options = with lib; {
    enable = mkBoolOpt' true; # enable by default
  };

  config =
    { cfg }:
    {
      nixpkgs.overlays = [ inputs.auto-follow.overlays.default ];
      environment = {
        sessionVariables = {
          XDG_CACHE_HOME = "$HOME/.cache";
          XDG_CONFIG_HOME = "$HOME/.config";
          XDG_DATA_HOME = "$HOME/.local/share";
          XDG_BIN_HOME = "$HOME/.local/bin";
          # To prevent firefox from creating ~/Desktop.
          XDG_DESKTOP_DIR = "$HOME";
        };
        variables = {
          # Make some programs "XDG" compliant.
          LESSHISTFILE = "$XDG_CACHE_HOME/less.history";
          WGETRC = "$XDG_CONFIG_HOME/wgetrc";
        };
      };

      i18n.defaultLocale = "en_US.UTF-8";
      console = {
        keyMap = lib.mkForce "us";
      };

      environment.variables = {
        # Enable icons in tooling since we have nerdfonts.
        LOG_ICONS = "true";
      };
      environment.systemPackages = with pkgs; [
        font-manager
        all-follow
      ];
      fonts.packages = with pkgs; [
        noto-fonts
        noto-fonts-cjk-sans
        noto-fonts-cjk-serif
        noto-fonts-color-emoji
        nerd-fonts.jetbrains-mono

        ioga.libron
        ioga.libron.webfont
      ];
      time.timeZone = lib.mkDefault "America/Denver";

      services.earlyoom = {
        enable = true;
        freeMemThreshold = 5; # Trigger SIGTERM at 95% RAM used
        freeMemKillThreshold = 2; # Trigger SIGKILL at 98% RAM used
        enableNotifications = true;

        extraArgs = [
          "--avoid"
          "^(Hyprland|systemd|sshd|pipewire|mako)$"
          "--prefer"
          "^(Web Content|Isolated Web Co|cc1plus|rustc|cargo|ld|odin)$"
        ];
      };

      console.useXkbConfig = true;
      services.xserver.xkb = {
        layout = "us";
        options = "caps:escape";
      };
    };
}
