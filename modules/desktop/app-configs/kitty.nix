# Kitty. Layered into ~/.config/kitty/orbitos, and the include line is added to
# kitty.conf for you on first activation, so the shell's own kitty.conf keeps
# working and yours is pulled in after it.

{ config, lib, ... }:

{
  orbitos.apps.kitty = {
    enable = lib.mkDefault true;
    mode = lib.mkDefault "layer";
    layerTarget = lib.mkDefault "orbitos";
    extraActivation = ''
      # Ensure include directive is present in main kitty.conf
      mainConf="$baseTarget/kitty.conf"
      if [ -f "$mainConf" ]; then
        if ! grep -q "include ./$layerSubdir/kitty.conf" "$mainConf" && ! grep -q "include $layerSubdir/kitty.conf" "$mainConf"; then
          if [ -z "$DRY_RUN_CMD" ]; then
            printf "\n# OrbitOS overrides\ninclude ./$layerSubdir/kitty.conf\n" >> "$mainConf"
          fi
        fi
      fi
    '';
  };

  # Automatically disable upstream illogical-impulse kitty dotfiles when in overwrite mode
  programs.illogical-impulse.dotfiles.kitty.enable = lib.mkDefault (
    config.orbitos.apps.kitty.enable && config.orbitos.apps.kitty.mode != "overwrite"
  );
}
