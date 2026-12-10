# Server. Headless, never sleeps, runs the Docker stacks in ../../modules/services.
#
# No desktop, no Home Manager, no display server. A server host is mostly
# imports plus a hostname.

{ pkgs, lib, ... }:

{
  imports = [
    # --- Hardware -------------------------------------------------------
    # Make sure to generate a hardware-configuration.nix using
    # sudo nixos-generate-config --dir hosts/desktop
    ./hardware-configuration.nix
    ../../modules/hardware/default.nix
    ../../modules/hardware/swap.nix # Remove if you don't want ZRAM or Swap

    # Declarative partitioning. Commented out on purpose: disko writes a
    # partition table on every build, which is what you want while setting a
    # machine up from bare metal and never what you want afterwards. To use
    # it, delete the ./hardware-configuration.nix line above and uncomment
    # this one, then edit disko.nix for your disk.
    #./disko.nix

    # Uncomment the hardware that matches what this machine has
    # CPU
    #../../modules/hardware/amd-cpu.nix # Any AMD CPU
    #../../modules/hardware/intel-cpu.nix # Any Intel CPU
    #../../modules/hardware/universal-cpu.nix # Only for non-constant hosts
    # GPU (For local AI?)
    #../../modules/hardware/nvidia-desktop.nix # Full sized NVIDIA GPUs
    #../../modules/hardware/nvidia-hybrid.nix # Laptops with NVIDIA GPUs
    #../../modules/hardware/nvidia-legacy.nix # Older NVIDIA GPUs
    #../../modules/hardware/intel-integrated.nix # Intel CPU with no dGPU
    #../../modules/hardware/intel-arc # Intel Arc GPUs
    #../../modules/hardware/amd-gpu.nix # AMD Radeon GPUs
    #../../modules/hardware/universal-gpu.nix # Only for non-constant hosts

    # --- Users ----------------------------------------------------------
    ../../users/user
    ../../users/dev # a second, non-sudo account for day to day work
    # add any other user you want here

    # --- Modules --------------------------------------------------------
    ../../modules/core
    ../../modules/roles/server.nix # 24/7 behaviour, Tailscale routing & more
    ../../modules/services # Docker stacks and /srv layout
    ../../modules/services/docker.nix

    # Backup server for `restic`. Off by default in
    # ../../modules/services/default.nix, enable it there.
    #../../modules/services/restic.nix
  ];

  # --- Machine identity ---------------------------------------------------
  networking.hostName = "server";
  system.stateVersion = "24.05";

  # Where this machine lives in your local network, and what domain its
  # services answer on. Both are read by ../../modules/roles/server.nix and
  # ../../modules/services/stacks/infra.nix, which hold the matching values.
}
