# Gaming Waydroid: minimal engine plus ARM translation tooling and a
# `play-android` launcher that runs games in an isolated Cage session.
# Enable with: mySystem.waydroid.gaming.enable = true;
{ config, lib, pkgs, ... }:

let
  cfg = config.mySystem.waydroid.gaming;
in
{
  options.mySystem.waydroid.gaming = {
    enable = lib.mkEnableOption "Gaming-optimized Waydroid setup with tools and wrappers";
  };

  config = lib.mkIf cfg.enable {
    mySystem.waydroid.minimal.enable = true;

    networking.firewall.trustedInterfaces = [ "waydroid0" ];

    environment.systemPackages = with pkgs; [
      waydroid-script
      cage
      android-tools

      (pkgs.writeShellScriptBin "play-android" ''
        #!/usr/bin/env bash
        set -e
        if [ -z "$1" ]; then
          echo "[!] Usage: play-android <package.name>"
          echo "    Example: play-android com.miHoYo.GenshinImpact"
          exit 1
        fi

        echo "[+] Booting Waydroid engine for gaming environment..."
        waydroid session start &

        echo "[+] Launching $1 in an isolated Cage Wayland session..."
        cage -s -- waydroid app launch "$1"
      '')
    ];
  };
}
