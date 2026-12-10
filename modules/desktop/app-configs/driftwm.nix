{ config, lib, ... }:

{
  orbitos.apps.driftwm = {
    enable = lib.mkDefault true;
    mode = lib.mkDefault "overwrite";
    targetDir = lib.mkDefault "$HOME/.config/driftwm";
    layerTarget = lib.mkDefault "";
  };
}
