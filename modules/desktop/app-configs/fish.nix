# Fish. Off by default, and the upstream fish dotfiles are turned off too, so
# the only fish config in play is the one in ../../modules/core/default.nix plus
# anything you layer in from ../../config/fish/conf.d.
#
# Turn it on with:
#   orbitos.apps.fish.enable = true;

{ config, lib, ... }:

{
  # Fish is managed globally via NixOS programs.fish in modules/core/default.nix
  orbitos.apps.fish = {
    enable = lib.mkDefault false;
    mode = lib.mkDefault "layer";
    layerTarget = lib.mkDefault "conf.d";
  };

  # Automatically disable upstream illogical-impulse fish dotfiles
  programs.illogical-impulse.dotfiles.fish.enable = lib.mkDefault false;
}
