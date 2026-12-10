# Intel processors: microcode updates and KVM for virtualisation.
#
# thermald is off by default. On a laptop the firmware already throttles and
# the two fight each other; turn it on for a desktop if you want it.

{ config, lib, ... }:

{
  # --- INTEL CPU MICROCODE ---
  hardware.cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;

  # --- INTEL VIRTUALIZATION ---
  boot.kernelModules = [ "kvm-intel" ];

  # --- THERMAL THROTTLING MANAGEMENT ---
  services.thermald.enable = lib.mkDefault false;
}
