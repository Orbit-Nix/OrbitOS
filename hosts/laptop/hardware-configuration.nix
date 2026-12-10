# Placeholder hardware description. It will not boot.
#
# Replace it with your machine's real one, either by
#   sudo nixos-generate-config --dir hosts/laptop
# which drops a generated hardware-configuration.nix in this directory, or by
# filling in the placeholders below by hand:
#   lsblk -f                        # find your partitions
#   ls -l /dev/disk/by-uuid/        # copy the UUIDs
#
# The UUIDs below are deliberately all zeroes. A build with this file
# installed fails to mount / and stops, rather than quietly mounting the
# wrong disk.

{
  config,
  lib,
  pkgs,
  modulesPath,
  ...
}:

{
  imports = [
    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  # Modules your disk and controller need early in boot. Keep what the
  # generated file gave you; the hardware modules under ../../modules/hardware
  # add the rest.
  boot.initrd.availableKernelModules = [ ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ ];
  boot.extraModulePackages = [ ];

  fileSystems."/" = {
    device = "/dev/disk/by-uuid/00000000-0000-0000-0000-000000000000";
    fsType = "ext4";
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-uuid/0000-0000";
    fsType = "vfat";
    options = [
      "fmask=0077"
      "dmask=0077"
    ];
  };

  swapDevices = [ ];

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";

  # Hybrid graphics laptops need to know which PCIe slot holds which GPU.
  # Find yours with: lspci -nn | grep -i vga
  hardware.nvidia.prime.intelBusId = lib.mkDefault "PCI:0:2:0";
  hardware.nvidia.prime.nvidiaBusId = lib.mkDefault "PCI:2:0:0";
}
