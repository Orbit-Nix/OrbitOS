# Hyprland. Layered into ~/.config/hypr/custom, which is where the upstream
# illogical-impulse config expects overrides, so you get the upstream behaviour
# and your keybinds and rules on top.
#
# Your files live in ../../config/hypr/orbitos. Note the ordering in
# ../app-configs.nix: runtime generated files like monitors.conf are backed up
# before the shell's dotfiles overwrite anything, then restored afterwards.

{ config, lib, ... }:

{
  orbitos.apps.hypr = {
    enable = lib.mkDefault true;
    mode = lib.mkDefault "layer";
    layerTarget = lib.mkDefault "custom";
  };
}
