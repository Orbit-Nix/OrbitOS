# Imports every .nix file sitting next to this one, so adding a file is all it
# takes to manage another application's config. No need to touch a list.

{ lib, ... }:

let
  entries = builtins.readDir ./.;
  nixFiles = lib.filterAttrs (
    name: type: type == "regular" && lib.hasSuffix ".nix" name && name != "default.nix"
  ) entries;
in
{
  imports = map (name: ./. + "/${name}") (builtins.attrNames nixFiles);
}
