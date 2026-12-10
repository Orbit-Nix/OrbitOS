# AMD Radeon graphics. amdgpu goes in the initrd so the display comes up at the
# right resolution instead of a low resolution fallback.
#
# ppfeaturemask is set to all ones, which is what CoreCtrl needs to overclock,
# undervolt and set fan curves. If you do not want that, set it back to the
# default in your host file with lib.mkForce.

{ pkgs, ... }:

{
  # --- AMDGPU KERNEL MODULE & EARLY KMS ---
  boot.initrd.kernelModules = [ "amdgpu" ];

  # --- AMD GRAPHICS & ROCm COMPUTE ---
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      rocmPackages.clr.icd # ROCm OpenCL ICD
      libvdpau-va-gl
    ];
    extraPackages32 = with pkgs.pkgsi686Linux; [
      libvdpau-va-gl
    ];
  };

  # Enable full GPU overclocking / undervolting / fan curves via CoreCtrl
  boot.kernelParams = [ "amdgpu.ppfeaturemask=0xffffffff" ];
  programs.corectrl.enable = true;

  # ROCm / HIP symlink for apps requiring standard /opt/rocm path
  systemd.tmpfiles.rules = [
    "L+ /opt/rocm/hip - - - - ${pkgs.rocmPackages.clr}"
  ];

  # GPU monitoring
  environment.systemPackages = with pkgs; [
    radeontop
    clinfo
  ];
}
