# Both CPU vendors at once, which is what the portable install needs: you do
# not know what you are going to boot on. Harmless on a machine you do know,
# the unused module simply never loads.

{
  config,
  lib,
  pkgs,
  ...
}:

{
  # --- AMD & INTEL CPU MICROCODE ---
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
  hardware.cpu.amd.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

  # --- AMD & INTEL VIRTUALIZATION ---
  boot.kernelModules = [
    "kvm-intel"
    "kvm-amd"
  ];
}
