# Intel integrated graphics: UHD, Iris Xe, HD Graphics. This is what actually
# plays video in a browser, so the VA-API drivers matter more than they look.
#
# Both generations of driver are installed, iHD for Gen 8 and newer and i965 for
# Gen 7 and older, and iHD is the default. An older card that comes up with
# broken video playback is the iHD default picking a driver it cannot use.

{ lib, pkgs, ... }:

{
  # --- INTEL INTEGRATED GRAPHICS (UHD / Iris Xe / HD Graphics) ---
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      intel-media-driver # Modern VA-API (iHD) for Gen 8+
      intel-vaapi-driver # Legacy VA-API (i965) for Gen 7 and older
      libvdpau-va-gl
    ];
    extraPackages32 = with pkgs.pkgsi686Linux; [
      intel-media-driver
      intel-vaapi-driver
      libvdpau-va-gl
    ];
  };

  # Set default VA-API driver to modern iHD
  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = lib.mkDefault "iHD";
  };
}
