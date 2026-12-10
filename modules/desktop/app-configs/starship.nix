# Starship, the shell prompt. Overwritten rather than layered, because a prompt
# is one file and half of yours is worse than none. Yours is in
# ../../config/starship.

{ lib, ... }:

{
  orbitos.apps.starship = {
    enable = lib.mkDefault true;
    mode = lib.mkDefault "overwrite";
  };
}
