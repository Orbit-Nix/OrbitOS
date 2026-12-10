# The desktop shell: the window manager, bar, and widgets you actually look at.
#
# There are four of them and they are all installed side by side, so switching
# costs a logout rather than a rebuild. One is active, chosen by
# orbitos.desktop.shell in your host file:
#
#   end4-pC   illogical-impulse, Material 3, quickshell
#   midnight  a Caelestia fork, the calmer of the two
#   dms       DankMaterialShell, feature heavy, plugin registry
#   none      no shell at all, useful for a machine you drive over SSH
#
# Each shell below declares its own enable option, so you can leave a shell
# installed but inactive. ./switcher.nix is what starts the active one at login.

{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:

{
  imports = [
    inputs.illogical-flake.homeManagerModules.default
    inputs.dms.homeModules.dank-material-shell
    ./end4-pC.nix
    ./midnight.nix
    ./dms.nix
    ./ii-vynx.nix
    ./noctalia.nix
    ./switcher.nix
  ];

  options.orbitos.desktop = {
    shell = lib.mkOption {
      type = lib.types.enum [
        "end4-pC"
        "illogical-impulse"
        "midnight"
        "caelestia"
        "dms"
        "ii-vynx"
        "noctalia"
        "none"
      ];
      default = "end4-pC";
      example = "midnight";
      description = ''
        The active desktop shell suite for OrbitOS.
        Choices:
          - "end4-pC"   : Illogical Impulse Material 3 Quickshell desktop
          - "midnight"  : Midnight Shell (dim-ghub/midnight-shell) Caelestia fork
          - "dms"       : DankMaterialShell (AvengeMedia/DankMaterialShell)
          - "ii-vynx"   : ii-vynx (Illogical Impulse fork by vaguesyntax)
          - "noctalia"  : Noctalia Shell
          - "none"      : No desktop shell bar/widgets
      '';
    };
  };
}
