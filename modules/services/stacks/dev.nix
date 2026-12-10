# The dev stack: things you need while working, not while relaxing.
#
#   pocketbase   a small backend with an admin UI, good for prototypes
#   gitea        your own git server
#   it-tools     the handy browser toolbox of cheatsheets and converters
#   homepage     a dashboard of links, the one the nginx proxy points at
#   uptime-kuma  watches your services and tells you when they stop
#
# homepage and uptime-kuma are the two the reverse proxy expects on ports 8083
# and 3002. If you delete them, delete the matching server block in ./infra.nix
# too.

{ ... }:

let
  timeZone = "UTC"; # your timezone, same as time.timeZone in ../../core
in
{
  environment.etc."stacks/dev/docker-compose.yml".text = ''
    name: dev

    services:
      pocketbase:
        image: ghcr.io/muchobien/pocketbase:latest
        container_name: pocketbase
        restart: unless-stopped
        ports:
          - "8090:8090"
        volumes:
          - /srv/apps/pocketbase/pb_data:/pb_data
          - /srv/apps/pocketbase/pb_public:/pb_public
        environment:
          - TZ=${timeZone}

      gitea:
        image: gitea/gitea:latest
        container_name: gitea
        restart: unless-stopped
        ports:
          - "3001:3000"
          - "2222:22"
        volumes:
          - /srv/apps/gitea:/data
          - /etc/localtime:/etc/localtime:ro
        environment:
          - USER_UID=1000
          - USER_GID=1000

      it-tools:
        image: corentinth/it-tools:latest
        container_name: it_tools
        restart: unless-stopped
        ports:
          - "8084:80"

      homepage:
        image: ghcr.io/gethomepage/homepage:latest
        container_name: homepage
        restart: unless-stopped
        ports:
          - "8083:3000"
        volumes:
          - /srv/apps/homepage:/app/config
          - /srv/apps/homepage/icons:/app/public/icons:ro
          - /var/run/docker.sock:/var/run/docker.sock:ro
        environment:
          - TZ=${timeZone}

      uptime-kuma:
        image: louislam/uptime-kuma:latest
        container_name: uptime_kuma
        restart: unless-stopped
        ports:
          - "3002:3001"
        volumes:
          - /srv/apps/uptime-kuma:/app/data
        environment:
          - TZ=${timeZone}

    networks:
      # The same network the reverse proxy and Authelia live on, declared
      # external because ./infra.nix creates it.
      authelia-net:
        external: true
  '';

  systemd.tmpfiles.rules = [
    "d /srv/stacks/dev 0755 root root -"
    "d /srv/apps/homepage 0755 root root -"
    "d /srv/apps/homepage/icons 0775 1000 1000 -"
    "d /srv/apps/uptime-kuma 0755 root root -"
    "d /srv/apps/pocketbase/pb_data 0770 1000 1000 -"
    "d /srv/apps/pocketbase/pb_public 0770 1000 1000 -"
    "d /srv/apps/gitea 0770 1000 1000 -"
    "L+ /srv/stacks/dev/docker-compose.yml 0644 root root - /etc/stacks/dev/docker-compose.yml"
  ];
}
