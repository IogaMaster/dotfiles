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

      networking.extraHosts = ''
        # --- OpenAI / ChatGPT (IPv6) ---
        ::1 chatgpt.com
        ::1 www.chatgpt.com
        ::1 openai.com
        ::1 www.openai.com
        ::1 api.openai.com
        ::1 chat.openai.com
        ::1 platform.openai.com

        # # --- Google Gemini / Bard (IPv6) ---
        # ::1 gemini.google.com
        # ::1 bard.google.com
        # ::1 ai.google.com
        # ::1 makersuite.google.com

        # --- Anthropic Claude (IPv6) ---
        ::1 anthropic.com
        ::1 www.anthropic.com
        ::1 claude.ai
        ::1 www.claude.ai
        ::1 api.anthropic.com

        # --- Perplexity (IPv6) ---
        ::1 perplexity.ai
        ::1 www.perplexity.ai
        ::1 labs.perplexity.ai
        ::1 api.perplexity.ai

        # --- Meta AI (IPv6) ---
        ::1 meta.ai
        ::1 www.meta.ai
        ::1 ai.facebook.com

        # --- Mistral (IPv6) ---
        ::1 mistral.ai
        ::1 www.mistral.ai
        ::1 api.mistral.ai

        # --- xAI / Grok (IPv6) ---
        ::1 x.ai
        ::1 www.x.ai
        ::1 grok.x.ai
        ::1 api.x.ai

        # --- Cohere (IPv6) ---
        ::1 cohere.com
        ::1 www.cohere.com
        ::1 api.cohere.ai

        # --- HuggingFace Chat (IPv6) ---
        ::1 huggingface.co
        ::1 www.huggingface.co
        ::1 api-inference.huggingface.co

        # --- IBM Watson (IPv6) ---
        ::1 ibm.com
        ::1 cloud.ibm.com
        ::1 watson.ibm.com
      '';

      console.useXkbConfig = true;
      services.xserver.xkb = {
        layout = "us";
        options = "caps:escape";
      };
    };
}
