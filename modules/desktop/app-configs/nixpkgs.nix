# A hook for the nixpkgs config in ../../config/nixpkgs, so the package set
# lives in one obvious place instead of being spread across modules. There are
# no dotfiles to copy here, which is why it is a whole module for one line.

{ config, lib, ... }:

{
  orbitos.apps.nixpkgs = {
    enable = lib.mkDefault true;
    mode = lib.mkDefault "overwrite";
  };
}
