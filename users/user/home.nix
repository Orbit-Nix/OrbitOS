# Home Manager environment for the primary account. Imported automatically by
# flake.nix for whichever account `username` points at.
#
# This is the personal half of a host: which desktop shell, which dotfiles,
# which theme. The system half lives in ../../modules.

{
  pkgs,
  inputs,
  osConfig,
  lib,
  ...
}:

{
  # --- Wallpapers ---------------------------------------------------------
  # Copied to ~/Pictures/Wallpapers. The shells read from here, and so does
  # the cursor script in config/cursor, which samples the wallpaper to pick
  # a matching accent colour. Add your own by dropping files into
  # ../../modules/desktop/assets/Wallpapers.
  home.file."Pictures/Wallpapers" = {
    source = ../../modules/desktop/assets/Wallpapers;
    recursive = true;
  };

  # --- Icons and Qt -------------------------------------------------------
  home.packages = with pkgs; [
    whitesur-icon-theme
  ];

  # These two are set with mkForce because the desktop shells also write them,
  # which otherwise makes every activation fail with a conflict. Forcing them
  # means the values below always win.
  xdg.configFile."gtk-3.0/settings.ini".force = lib.mkForce true;
  xdg.configFile."gtk-4.0/settings.ini".force = lib.mkForce true;

  gtk = {
    enable = true;
    iconTheme = {
      name = "WhiteSur";
      package = pkgs.whitesur-icon-theme;
    };
  };

  qt = {
    enable = true;
    platformTheme.name = "qt6ct";
    style.name = "";
  };

  # --- Desktop shell and dotfiles -----------------------------------------
  imports = [
    ../../modules/desktop/shells
    ../../modules/desktop/app-configs.nix
  ];

  # Picks up the shell the host asked for in mySystem.desktop.shell. Hosts that
  # do not set one get end4-pC.
  orbitos.desktop.shell = lib.mkDefault (osConfig.mySystem.desktop.shell or "end4-pC");

  # --- Dotfile deployment -------------------------------------------------
  # app-configs.nix reads config/ and copies it into ~/.config. The profile
  # name lets you keep several variants of the same app side by side, for
  # example config/gtk-4.0/orbitos/custom.css.
  orbitos = {
    enable = true;
    profile = "orbitos";
  };

  home.stateVersion = "24.05";
}
