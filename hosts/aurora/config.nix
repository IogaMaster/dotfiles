{
  lib,
  inputs,
  config,
  pkgs,
  ...
}:
let
  hostJson = builtins.fromJSON (builtins.readFile ./host.tf.json);
in
{
  imports = [
    inputs.disko.nixosModules.disko
    (import "${inputs.self}/disks/impermanence.nix" {
      inherit lib;
      device = "/dev/nvme0n1";
    })
    ./remote-desktop.nix
  ];
  hardware.facter.reportPath = ./facter.json;
  # # FIX: Currently broken, see: https://github.com/NixOS/nixpkgs/issues/485579
  # hardware.facter.detected.boot.graphics.kernelModules = lib.mkForce [ ];
  networking.hostName = hostJson.hostname;

  # With the new cooler, I can now up the wattage without overheating, this goes from 65w to 180w
  systemd.tmpfiles.settings."10-powercap" = {
    "/sys/class/powercap/intel-rapl/intel-rapl:0/constraint_0_power_limit_uw"."f+" = {
      argument = "180000000";
    };
    "/sys/class/powercap/intel-rapl/intel-rapl:0/constraint_1_power_limit_uw"."f+" = {
      argument = "180000000";
    };
  };

  boot.kernel.sysctl."kernel.sysrq" = 1;

  services.journald.settings.Journal = {
    SyncIntervalSec = "1s";
    RateLimitBurst = 0;
  };

  impermanence.enable = true;

  services.tailscale.enable = true;
  environment.systemPackages = with pkgs; [
    tailscale
    vintagestory

    ocl-icd
    rocmPackages.clr.icd
    blender
  ];
  virtualisation = {
    containers.enable = true;
    podman = {
      enable = true;
      # Optional: alias `docker` to `podman`
      dockerCompat = true;
      # Required if containers need DNS resolution between each other
      defaultNetwork.settings.dns_enabled = true;
    };
  };

  ioga = {
    apps.musicbot.enable = true;
    services.llms.enable = true;
    apps.recording.enable = true;
    apps.obsidian.enable = true;
    apps.emacs.enable = true;
    hardware = {
      amd.enable = true;
      audio.enable = true;
      networking = {
        enable = true;
        interface = "eno1";
        staticAddress = hostJson.ipv4;
      };
    };
    apps.tools.git.enable = true;
    profiles.desktop.enable = true;
    profiles.gaming.enable = true;
  };

  system.stateVersion = "26.05";
}
