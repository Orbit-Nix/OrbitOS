# Placeholder hardware description. It will not boot.
#
# Replace it with your machine's real one, either by
#   sudo nixos-generate-config --dir hosts/server
# or by filling in the placeholders below by hand.
#
# A server usually wants more than the minimum: consider letting disko own
# the layout instead (see disko.nix and hosts/server/default.nix), and give
# /srv its own subvolume if you keep large amounts of media or backups.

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
}
