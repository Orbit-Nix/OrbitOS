# Services for a server: the /srv layout, groups, the Docker stacks, and
# optionally a backup server. Imported by server hosts.
#
# Docker itself lives in ./docker.nix rather than here, because a host can have
# Docker without wanting the rest of this.

{ pkgs, lib, ... }:

{
  imports = [
    ./filesystem.nix # creates /srv on boot
    ./users.nix # media and pocketbase groups
    ./stacks/default.nix
    # A restic server others back up to. Uncomment to listen on port 8000.
    #./restic.nix
  ];
}
