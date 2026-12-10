# Optional TTY quality-of-life module.
# Import this on machines where you want a nicer console/TTY experience.
{ config, lib, pkgs, ... }:

{
  # --- CONSOLE FONT & UNICODE ---
  console = {
    font = lib.mkDefault "ter-v32b";
    useXkbConfig = true;
  };

  # --- FRAMEBUFFER / TTY RENDERING ---
  boot.kernelParams = [
    "fbcon=rotate:0"
    "vt.global_cursor_default=1"
    "video=efifb:auto"
    "drm.edid_firmware=auto"
  ];

  # --- TMUX USER SERVICE FOR PERSISTENT TTY SESSIONS ---
  systemd.user.services.ttmux = {
    description = "Tmux session for TTY persistence";
    wantedBy = [ "default.target" ];
    serviceConfig = {
      Type = "forking";
      ExecStart = "${pkgs.tmux}/bin/tmux new-session -d -s tty-main";
      ExecStop = "${pkgs.tmux}/bin/tmux kill-session -t tty-main";
      Restart = "on-failure";
    };
  };

  environment.systemPackages = with pkgs; [
    terminus_font
    tmux
    fbset
  ];
}
