{ pkgs, lib, username ? "user", ... }:

{
  environment.systemPackages = [ pkgs.moonlight-qt ];

  # Boot-menu profile: launches Moonlight directly in a lightweight kiosk session
  specialisation."remote-kiosk".configuration = {
    services.displayManager.gdm.enable = lib.mkForce false;
    services.desktopManager.gnome.enable = lib.mkForce false;
    programs.hyprland.enable = lib.mkForce false;

    services.cage = {
      enable = true;
      user = username;
      program = "${pkgs.writeShellScript "kiosk-session" ''
        # Optional: Send Wake-on-LAN to remote streaming host before launching Moonlight:
        # (${pkgs.openssh}/bin/ssh -o ConnectTimeout=5 host "${pkgs.wakeonlan}/bin/wakeonlan 00:11:22:33:44:55" || true) &
        exec ${pkgs.moonlight-qt}/bin/moonlight
      ''}";
    };
  };
}

