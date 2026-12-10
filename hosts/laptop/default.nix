# Laptop. The machine you carry around and remote into the desktop from.
#
# Determines the hardware, features, installed apps and defaul shell

{ pkgs, lib, ... }:

{
  imports = [
    # --- Hardware -------------------------------------------------------
    # Make sure to generate a hardware-configuration.nix using
    # sudo nixos-generate-config --dir hosts/desktop
    ./hardware-configuration.nix
    ../../modules/hardware/default.nix
    ../../modules/hardware/swap.nix # Remove if you don't want ZRAM or Swap

    # Uncomment the hardware that matches what this machine has
    # CPU
    #../../modules/hardware/amd-cpu.nix # Any AMD CPU
    #../../modules/hardware/intel-cpu.nix # Any Intel CPU
    #../../modules/hardware/universal-cpu.nix # Only for non-constant hosts
    # GPU
    #../../modules/hardware/nvidia-desktop.nix # Full sized NVIDIA GPUs
    #../../modules/hardware/nvidia-hybrid.nix # Laptops with NVIDIA GPUs
    #../../modules/hardware/nvidia-legacy.nix # Older NVIDIA GPUs
    #../../modules/hardware/intel-integrated.nix # Intel CPU with no dGPU
    #../../modules/hardware/intel-arc # Intel Arc GPUs
    #../../modules/hardware/amd-gpu.nix # AMD Radeon GPUs
    #../../modules/hardware/universal-gpu.nix # Only for non-constant hosts

    # --- Users ----------------------------------------------------------
    ../../users/user
    # add any other user you want here

    # --- Modules --------------------------------------------------------
    ../../modules/core
    ../../modules/desktop
    ../../modules/desktop/apps.nix
    ../../modules/desktop/gaming.nix
    # ../../modules/desktop/ollama.nix # local LLMs, only for NVIDIA GPUs currently
    ../../modules/desktop/remote-desktop/client.nix # Moonlight client for your desktop
  ];

  # --- Machine identity ---------------------------------------------------
  networking.hostName = "laptop";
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

    ais = [
      "opencode"
    ];

    messaging = true; # beeper, vesktop, signal
    media = true; # krita, gimp, inkscape, obs-studio, music players
    sync = true; # localsend, rquickshare, proton-vpn, scrcpy
  };

  # --- Gaming --------------------------------------------------------------
  # Select the game launchers and features you want to have installed, multiple
  # selections supported. Does not install actual games.
  # See modules/desktop/apps.nix for a full list or if you want to add more.
  mySystem.gaming = {
    enable = true;

    optimizations = true; # GameMode and Gamescope
    controllers = true; # Xbox and DualSense support

    launchers = [
      "steam"
    ];

    minecraft = [
      "prism"
    ];

    emulators = [ ];

    tools = [
      "mangohud"
    ];
  };
}
