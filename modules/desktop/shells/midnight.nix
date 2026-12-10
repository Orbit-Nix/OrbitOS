# Midnight Shell: a Caelestia fork, for when end4-pC is more than you want.
#
# Same approach as end4-pC: take the shell from the input, patch its colour
# script so the cursor theme follows along, then let ./switcher.nix start it.
# systemd autostart is turned off because the switcher owns login.

{
  config,
  pkgs,
  lib,
  inputs,
  ...
}:

let
  cfg = config.orbitos.shells.midnight;
  isCurrentShell = lib.elem config.orbitos.desktop.shell [ "midnight" "caelestia" ];
in
{
  options.orbitos.shells.midnight = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable the Midnight Shell.";
    };
  };

  imports = [ inputs.midnight-shell.homeManagerModules.default ];

  config = lib.mkIf (cfg.enable || isCurrentShell) {
    # Build and deploy Midnight Shell Quickshell configuration
    programs.caelestia = {
      enable = true;
      package = inputs.midnight-shell.packages.${pkgs.system}.default.overrideAttrs (old: {
        prePatch = (old.prePatch or "") + ''
                    for script in scripts/colors/applycolor.sh scripts/applycolor.sh scripts/color.sh; do
                      if [ -f "$script" ]; then
                        cat << 'EOF' >> "$script"

          # Dynamic Material Cursor integration
          if [ -x "$HOME/.config/cursor/cursor-material-set-color.sh" ]; then
            "$HOME/.config/cursor/cursor-material-set-color.sh" &
          fi
          EOF
                      fi
                    done
        '';
      });
      systemd.enable = false;
    };

    home.sessionVariables = lib.mkIf isCurrentShell {
      qsConfig = "midnight";
    };
  };
}
