{
  lib,
  colors,
  pkgs,
  ...
}@args:
lib.mkModule args "ioga.apps.musicbot" {
  config =
    { cfg }:
    {
      virtualisation.containers.enable = true;
      virtualisation.podman = {
        enable = true;
        autoPrune = {
          enable = true;
          flags = [ "--all" ];
        };
      };

      virtualisation.oci-containers = {
        backend = "podman";
        containers.muse = {
          image = "ghcr.io/museofficial/muse:2.12.2-yt-dlp-2026.12.6";
          autoStart = true;
          environment = {
            CACHE_LIMIT = "2GB";
            ENABLE_SPONSORBLOCK = "true";
            YT_DLP_AUTO_UPDATE = "true";
            # Uncomment if age-gated tracks require a cookie file:
            # YT_DLP_COOKIES_PATH = "/run/secrets/youtube-cookies.txt";
          };
          environmentFiles = [ "/var/lib/muse/bot.env" ];
          volumes = [
            "/var/lib/muse/data:/data:U"
            # Optional read-only cookie mount (kept outside /data):
            # "/var/lib/muse/youtube-cookies.txt:/run/secrets/youtube-cookies.txt:ro"
          ];
        };
      };

      systemd.tmpfiles.rules = [
        "d /var/lib/muse 0700 root root -"
        "d /var/lib/muse/data 0755 root root -"
      ];
    };
}
