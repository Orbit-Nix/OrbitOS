# Declarative partitioning with disko. Nothing here runs until you import
# this file from hosts/server/default.nix, which is commented out by default
# because disko repartitions the disk on every build.
#
# Use it when you are setting a machine up from bare metal and you are happy
# for the disk to be wiped. Edit `device` below to your disk, check the
# partition sizes, then:
#   sudo nix run github:nix-community/disko -- --mode disko hosts/server

{ pkgs, lib, ... }:

{
  disko.devices = {
    disk = {
      main = {
        type = "disk";

        # Which disk to partition. Check with: lsblk -d -o NAME,SIZE,MODEL
        device = lib.mkDefault "/dev/sda";

        content = {
          type = "gpt";
          partitions = {
            ESP = {
              priority = 1;
              name = "ESP";
              size = "1G";
              type = "EF00";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = [
                  "fmask=0077"
                  "dmask=0077"
                ];
              };
            };

            root = {
              size = "100%";
              content = {
                type = "btrfs";
                extraArgs = [ "-f" ];
                subvolumes = {
                  "@" = {
                    mountpoint = "/";
                    mountOptions = [
                      "compress=zstd"
                      "noatime"
                    ];
                  };
                  "@home" = {
                    mountpoint = "/home";
                    mountOptions = [
                      "compress=zstd"
                      "noatime"
                    ];
                  };
                  "@nix" = {
                    mountpoint = "/nix";
                    mountOptions = [
                      "compress=zstd"
                      "noatime"
                    ];
                  };
                  # /srv holds the Docker stacks and your media.
                  # Back this one up, not just /.
                  "@srv" = {
                    mountpoint = "/srv";
                    mountOptions = [
                      "compress=zstd"
                      "noatime"
                    ];
                  };
                  "@var_log" = {
                    mountpoint = "/var/log";
                    mountOptions = [
                      "compress=zstd"
                      "noatime"
                    ];
                  };
                  "@snapshots" = {
                    mountpoint = "/.snapshots";
                    mountOptions = [
                      "compress=zstd"
                      "noatime"
                    ];
                  };
                };
              };
            };
          };
        };
      };
    };
  };

  # Monthly integrity check of the root subvolume.
  services.btrfs.autoScrub = {
    enable = true;
    interval = "monthly";
    fileSystems = [ "/" ];
  };

  environment.systemPackages = with pkgs; [
    btrfs-progs
    compsize
  ];
}
