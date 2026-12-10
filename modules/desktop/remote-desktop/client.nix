# Remote desktop client: a boot entry that wakes your desktop and goes
# straight into it, with no window manager in the way.
#
# Imported by hosts that are not the machine you stream from. Once built, pick
# "remote-kiosk" from the boot menu and the laptop becomes a thin client for
# the desktop: it sends a Wake-on-LAN packet over SSH, then starts Moonlight.
#
# Before first use, set the two values at the top of the kiosk session below:
# the SSH host to wake, and that machine's MAC address
# (lspci -nn | grep -i ethernet on the desktop).

{
  pkgs,
  lib,
  username ? "user",
  ...
}:

{
  environment.systemPackages = [ pkgs.moonlight-qt ];

  # A specialisation is a whole second configuration attached to the same
  # installation, selectable from the bootloader. Nothing here affects a
  # normal boot.
  specialisation."remote-kiosk".configuration = {
    # Nothing here needs a desktop, so take the display server away with it.
    services.displayManager.gdm.enable = lib.mkForce false;
    services.desktopManager.gnome.enable = lib.mkForce false;
    programs.hyprland.enable = lib.mkForce false;

    services.cage = {
      enable = true;
      user = username;
      program = "${pkgs.writeShellScript "kiosk-session" ''
        # Wake the host first, but do not wait around if it fails: the desktop
        # may already be running, or the SSH alias may be wrong.
        (sleep 2 && ${pkgs.openssh}/bin/ssh -o ConnectTimeout=5 -o StrictHostKeyChecking=no server "${pkgs.wakeonlan}/bin/wakeonlan 00:11:22:33:44:55" || true) &
        exec ${pkgs.moonlight-qt}/bin/moonlight
      ''}";
    };
  };
}
