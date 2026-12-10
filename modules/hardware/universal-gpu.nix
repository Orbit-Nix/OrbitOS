# Both GPU vendors at once, for the same reason as universal-cpu.nix.
#
# libva-vdpau-driver is in there so that something asking for Vulkan but going through
# VA-API, which is most games and all browsers, still works on Intel.

{ pkgs, ... }:

{
  # --- HARDWARE ACCELERATION ---
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver
      libva-vdpau-driver
      libvdpau-va-gl
    ];
  };
}
