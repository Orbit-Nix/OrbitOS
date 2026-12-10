# restic as a backup server, so other machines can push their backups here
# over the network instead of to a third party.
#
# Disabled in ./default.nix because it opens a port. Enable it there if you
# want it, then point a client at it:
#
#   restic -r restic:8000 backup ~/Documents
#
# The repository lives in /srv/data/backups/restic, created by
# ./filesystem.nix. Back that directory up separately: a backup server whose
# own disk is the only copy is not a backup.

{ pkgs, lib, ... }:

{
  services.restic.server = {
    enable = true;
    listenAddress = "0.0.0.0:8000";
    dataDir = "/srv/data/backups/restic";

    # Refuse to delete anything. Restoring is still allowed.
    appendOnly = true;
    privateRepos = false;
  };

  networking.firewall.allowedTCPPorts = [ 8000 ];
}
