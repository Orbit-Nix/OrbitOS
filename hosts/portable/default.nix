# Portable. The same OS you use everyday but stored completely on a USB drive
# and safely bootable on any device, even those you don't own.
#
# This uses universal hardware files meant to be runnable on most devices.
# Is not guaranteed to run on literally everything tho, such as macbooks...
# The root filesystem is a small ext4 partition on the stick itself, so what
# you do is always there no matter the machine and never written to the
# machine itself.
#
# Partition and label the stick once, from any live Linux:
#   mkfs.ext4 -L PORTABLE_NIXOS /dev/sdX2
#   mkfs.vfat -n PORTABLE_BOOT /dev/sdX1
# Those labels are what universal-hardware-configuration.nix mounts by.

{ pkgs, lib, ... }:

{
  imports = [
    # --- Hardware -------------------------------------------------------
    ../../modules/hardware/universal-hardware-configuration.nix
    ../../modules/hardware/default.nix
    ../../modules/hardware/swap.nix
    ../../modules/hardware/universal-cpu.nix
    ../../modules/hardware/universal-gpu.nix

    # --- Users ----------------------------------------------------------
    ../../users/user
    ../../users/incognito # RAM-only account, everything is wiped on logout
    # add any other user you want here

    # --- Modules --------------------------------------------------------
    ../../modules/core
    ../../modules/desktop
    ../../modules/desktop/apps.nix
    ../../modules/desktop/gaming.nix
    # Enable to be able to use your own machine from any machine using this
    #../../modules/desktop/remote-desktop/client.nix
  ];

  # --- Machine identity ---------------------------------------------------
  networking.hostName = "portable";
  system.stateVersion = "24.05";

  # --- Desktop shell ------------------------------------------------------
  # This is only the default shell u use when u first open hyprland, you can
  # always use orbit shell to switch between them. pC is recommended
  # "end4-pC" | "midnight" | "dms" | "none"
  mySystem.desktop.shell = "end4-pC";

  # --- Apps ---------------------------------------------------------------
  # Select the apps you want to have installed, multiple selections supported.
  # See modules/desktop/apps.nix for a full list or if you want to add more.
  mySystem.apps = {
    enable = true;

    browsers = [
      "zen"
    ];

    fileManagers = [
      "nautilus"
    ];

    ides = [
      "vscode"
    ];

    ais = [ ];

    messaging = true;
    media = true;
    sync = true;
  };

  # --- Gaming --------------------------------------------------------------
  # Select the game launchers and features you want to have installed, multiple
  # selections supported. Does not install actual games.
  # See modules/desktop/apps.nix for a full list or if you want to add more.
  #
  # Gaming is not advised on portable but is possible. No launchers by default
  mySystem.gaming = {
    enable = true;

    optimizations = true;
    controllers = true;

    launchers = [ ];

    minecraft = [ ];

    emulators = [ ];

    tools = [ ];
  };
}
