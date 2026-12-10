# A second account with no sudo and no Home Manager, for work that should not
# touch your own environment. Useful on a shared server.
#
# Not imported by any example host. To use it, add the line below to the hosts
# that need it:
#   ../../users/dev

{ pkgs, lib, ... }:

{
  users.users.dev = {
    isNormalUser = true;
    description = "dev";

    # No "wheel" here on purpose: this account cannot become root.
    # pocketbase owns /srv/apps/pocketbase, see ../../modules/services/users.nix.
    group = "pocketbase";

    createHome = true;
    home = "/home/dev";

    # Locked by default. Set a password with `passwd dev` after first boot, or
    # add a public key below and leave it key-only.
    hashedPassword = "";

    openssh.authorizedKeys.keys = [
      # "ssh-ed25519 AAAA... you@laptop"
    ];
  };
}
