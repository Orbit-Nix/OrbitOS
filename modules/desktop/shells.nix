# The one setting a host file needs to choose a desktop shell:
#
#   mySystem.desktop.shell = "dms";
#
# It lives here, and not in ./shells/, for a slightly boring reason: a host is a
# NixOS module, so the option has to be declared by one too. It is imported by
# ../default.nix on the system side, and ../../users/user/home.nix reads it and
# hands it to the Home Manager side as orbitos.desktop.shell, which is what the
# shell modules actually act on.

{ config, lib, ... }:

{
  options.mySystem.desktop = {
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
        The active desktop shell suite for this host.
        Choices:
          - "end4-pC"   : Illogical Impulse Material 3 Quickshell desktop
          - "midnight"  : Midnight Shell (dim-ghub/midnight-shell) Caelestia fork
          - "dms"       : DankMaterialShell (AvengeMedia/DankMaterialShell)
          - "none"      : No desktop shell bar/widgets
      '';
    };
  };
}
