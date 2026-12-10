# The /srv directory layout every stack expects.
#
# tmpfiles creates these on boot, so a wiped /srv comes back by itself and a
# rebuild never fails on a missing directory. The stacks in ./stacks write
# into them, which is why they are declared here rather than created by hand.
#
#   /srv/stacks    the Compose files, symlinked in from /etc/stacks
#   /srv/apps      state and databases, one directory per application
#   /srv/data      your actual data: media, downloads, backups
#   /srv/infra     configuration for the infrastructure containers

{ pkgs, ... }:

{
  systemd.tmpfiles.rules = [
    # Top level
    "d /srv 0755 root root -"
    "d /srv/stacks 0755 root root -"
    "d /srv/data 0755 root root -"
    "d /srv/apps 0755 root root -"
    "d /srv/infra 0755 root root -"

    # /srv/data: media and downloads, group writable through the media group
    "d /srv/data/media 2775 root media -"
    "d /srv/data/media/movies 2775 root media -"
    "d /srv/data/media/shows 2775 root media -"
    "d /srv/data/media/music 2775 root media -"
    "d /srv/data/media/photos 2775 root media -"
    "d /srv/data/downloads 2775 root media -"
    "d /srv/data/pydio_workspaces 0770 root media -"
    "d /srv/data/backups 0755 root root -"
    "d /srv/data/backups/restic 0750 restic restic -"

    # /srv/apps: application state and databases
    "d /srv/apps/immich 0755 root root -"
    "d /srv/apps/jellyfin 0775 root media -"
    "d /srv/apps/pydio 0755 root root -"
    "d /srv/apps/arr-stack 0775 root media -"
    "d /srv/apps/gitea 0755 root root -"
    "d /srv/apps/hoarder 0755 root root -"
    "d /srv/apps/pocketbase 0770 root pocketbase -"

    # /srv/infra: networking, identity, security
    "d /srv/infra/authelia 0755 root root -"
    "d /srv/infra/authelia/data 0777 root root -"
    "d /srv/infra/vaultwarden 0755 root root -"
    "d /srv/infra/nginx 0755 root root -"
    "d /srv/infra/nginx/certs 0755 root root -"
    "d /srv/infra/pihole 0755 root root -"
    "d /srv/infra/redis 0750 root root -"

    # Dockhand persistent state
    "d /var/lib/dockhand 0755 root root -"
    "d /var/lib/dockhand/data 0755 root root -"
  ];
}
