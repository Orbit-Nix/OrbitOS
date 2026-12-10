# The desktop itself: the login screen, the compositor, audio, the desktop
# services, and the fonts.
#
# Every graphical host imports this. It is the NixOS half of a session; the
# Home Manager half, which is where the bar and the dotfiles live, is
# ../../users/user/home.nix. DriftWM and the Flatpak module come in through
# flake.nix, so this file does not set them up itself.
#
# The one thing worth knowing before you edit it: GDM is the login screen
# because the desktop shells are built to log in through it, and gnome-session
# is enabled because GDM needs it to run its own greeter, not because you get a
# GNOME desktop.

{
  config,
  lib,
  pkgs,
  ...
}:

let
  # The Material cursor theme that ../../config/cursor picks its accent colour
  # from. Not in nixpkgs, so it is built here: a download and a rename of the
  # extracted archive into ~/.icons.
  bibata-material-cursors = pkgs.stdenvNoCC.mkDerivation {
    pname = "bibata-material-cursors";
    version = "1.0.0";

    src = pkgs.fetchurl {
      url = "https://github.com/SakibShahariar/material-bibata-cursor/releases/download/v1.0.0/bibata-material-v1.0.0.tar.gz";
      hash = "sha256-oNf/+xff0yko4P9H99eq+PDqx91sD9LHZ/CekQJWJTI=";
    };

    sourceRoot = "bibata-material-v1.0.0";

    installPhase = ''
      runHook preInstall
      mkdir -p $out/share/icons
      cp -r Bibata-Material-* $out/share/icons/
      runHook postInstall
    '';

    meta = with pkgs.lib; {
      description = "Material Design Bibata Cursor Theme Collection (28 variants)";
      homepage = "https://github.com/SakibShahariar/material-bibata-cursor";
      license = licenses.gpl3;
      platforms = platforms.linux;
    };
  };
in
{
  imports = [
    # The one option a host sets to pick a shell, declared here rather than in
    # shells/ because the host setting it is a NixOS module and has to be able
    # to see the option.
    ./shells.nix
  ];

  # --- DISPLAY & SESSION ---------------------------------------------------
  services.xserver.enable = true;
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;
  programs.hyprland.enable = lib.mkDefault true;
  programs.dconf.enable = true;

  environment.systemPackages = [
    pkgs.nwg-displays # the display settings GUI
    pkgs.wlr-randr # the same thing for wlroots, useful under Hyprland
    bibata-material-cursors
  ];

  # --- THE SERVICES A DESKTOP EXPECTS TO EXIST -------------------------------
  services.geoclue2.enable = true; # location, for anything that asks
  services.upower.enable = true; # battery and firmware updates
  services.gvfs.enable = true; # removable disks and network shares
  services.gnome.gnome-keyring.enable = true; # the login keyring
  services.gnome.gnome-online-accounts.enable = true;
  programs.seahorse.enable = true; # "Passwords and Keys"
  security.pam.services.login.enableGnomeKeyring = true;

  # --- POLKIT, WHICH IS WHAT PROMPTS YOU FOR A PASSWORD ---------------------
  # Without an authentication agent, nothing graphical can ask for a password:
  # mounting a disk, changing a network setting, `pkexec` anything, all of it
  # fails silently or not at all.
  security.polkit.enable = true;
  systemd.user.services.polkit-gnome-authentication-agent-1 = {
    description = "polkit-gnome-authentication-agent-1";
    wantedBy = [ "graphical-session.target" ];
    wants = [ "graphical-session.target" ];
    after = [ "graphical-session.target" ];
    serviceConfig = {
      Type = "simple";
      ExecStart = "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1";
      Restart = "on-failure";
      RestartSec = 1;
      TimeoutStopSec = 10;
    };
  };

  # --- AUDIO ---------------------------------------------------------------
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true; # for the 32 bit Steam runtime
    pulse.enable = true; # for everything that only speaks PulseAudio
  };

  # --- PORTALS -------------------------------------------------------------
  # Screen sharing and screenshots. Sunshine needs the ScreenCast portal, so
  # without this the streaming host has nothing to capture.
  xdg.portal = {
    enable = true;
    extraPortals = [
      pkgs.xdg-desktop-portal-hyprland
      pkgs.xdg-desktop-portal-gtk
    ];
    config = {
      common.default = [ "gtk" ];
      hyprland = {
        default = [
          "hyprland"
          "gtk"
        ];
        "org.freedesktop.impl.portal.ScreenCast" = [ "hyprland" ];
        "org.freedesktop.impl.portal.Screenshot" = [ "hyprland" ];
      };
    };
  };

  # --- PACKAGE COMPATIBILITY -----------------------------------------------
  services.flatpak.enable = true;
  programs.appimage.binfmt = true; # AppImages run by double clicking them

  # --- FONTS ---------------------------------------------------------------
  # The nerd fonts are what the bar and the prompt draw their icons with. Drop
  # the ones your shell does not use.
  fonts.packages = with pkgs; [
    rubik
    nerd-fonts.jetbrains-mono
    nerd-fonts.ubuntu
    noto-fonts-color-emoji
    material-symbols
  ];
}
