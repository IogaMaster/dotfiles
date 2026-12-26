{
  lib,
  config,
  pkgs,
  ...
}@args:

lib.mkModule args "ioga.hardware.amd" {
  config =
    { cfg }:
    {
      boot = {
        initrd.kernelModules = [ "amdgpu" ];
        kernelParams = [
          "amdgpu.ppfeaturemask=0xfffd7fff"
          "amdgpu.gfxoff=0"
          "amdgpu.gpu_recovery=1"
          "amdgpu.lockup_timeout=10000"
          "amdgpu.noretry=0"
          "amdgpu.aspm=0"
          "amdgpu.runpm=0"
          "pcie_aspm=off"
          "processor.max_cstate=1"
        ];
      };

      environment.systemPackages = with pkgs; [
        ## Tools ##
        mesa-demos
        vulkan-tools
        clinfo
        libva-utils
        ## Monitor ##
        lact
        amdgpu_top
        nvtopPackages.amd
      ];

      # NixOS 26.11 has native LACT service support (replaces custom systemd.services.lactd)
      services.lact.enable = true;

      services.xserver.videoDrivers = [ "amdgpu" ];

      hardware = {
        graphics = {
          enable = true;
          enable32Bit = true;
          extraPackages = with pkgs; [
            rocmPackages.clr.icd
            libva-vdpau-driver
            libvdpau-va-gl
          ];
          extraPackages32 = with pkgs.pkgsi686Linux; [
            libva-vdpau-driver
            libvdpau-va-gl
          ];
        };
      };

      environment = {
        sessionVariables = {
          AMD_VULKAN_ICD = "RADV";
        };
      };
    };
}
