# Hardware support that every machine gets, whatever is in it: firmware,
# graphics, firmware updates over the air, disk health, power profiles,
# Bluetooth, and the tools you end up needing at 2am.
#
# Host files import this, plus one CPU module and one GPU module from this
# directory. Nothing here is specific to a laptop, a desktop or a server.

{ pkgs, ... }:

{
  # --- FIRMWARE BASE ---
  hardware.enableRedistributableFirmware = true;
  hardware.enableAllFirmware = true;

  # --- GRAPHICS BASE ---
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # --- FIRMWARE UPDATES (LVFS / fwupd) ---
  services.fwupd.enable = true;

  # --- STORAGE & SSD/NVME LIFECYCLE ---
  services.fstrim = {
    enable = true;
    interval = "weekly";
  };

  services.smartd = {
    enable = true;
    autodetect = true;
  };

  # --- DYNAMIC POWER MANAGEMENT ---
  services.power-profiles-daemon.enable = true;

  # --- BLUETOOTH BASE ---
  services.blueman.enable = true;
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        Enable = "Source,Sink,Media,Socket";
        Experimental = true;
      };
    };
  };

  # --- PERIPHERALS ---
  hardware.opentabletdriver.enable = true;
  services.hardware.openrgb.enable = true;

  # --- HARDWARE MONITORING & DIAGNOSTIC UTILITIES ---
  environment.systemPackages = with pkgs; [
    nvtopPackages.full
    vulkan-tools
    mesa-demos
    clinfo
    libva-utils
    smartmontools
    nvme-cli
    lm_sensors
    pciutils
    usbutils
    inxi
    fwupd
    openrgb
  ];
}
