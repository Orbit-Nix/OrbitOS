# Minimal Waydroid: just the Android app runner, no extras.
# Enable with: mySystem.waydroid.minimal.enable = true;
{ config, lib, pkgs, ... }:

let
  cfg = config.mySystem.waydroid.minimal;
in
{
  options.mySystem.waydroid.minimal = {
    enable = lib.mkEnableOption "Minimal working Waydroid environment for Android apps";
  };

  config = lib.mkIf cfg.enable {
    virtualisation.waydroid.enable = true;

    environment.systemPackages = with pkgs; [
      waydroid
      wl-clipboard
    ];
  };
}
