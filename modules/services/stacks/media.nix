# The media stack: Jellyfin for playback, the *arr stack for library
# management, and qBittorrent for downloads.
#
# State goes to /srv/apps, media to /srv/data/media. Both are created by
# ../filesystem.nix.
#
# PUID and PGID below are the user and group the containers write as. PGID has
# to match the media group in ../users.nix, which is 1050. PUID 1000 is the
# first account on a NixOS system, your own.

{ ... }:

let
  timeZone = "UTC"; # your timezone, same as time.timeZone in ../../core
  mediaGroup = 1050; # must match users.groups.media in ../users.nix
  userId = 1000; # your uid
in
{
  environment.etc."stacks/media/docker-compose.yml".text = ''
    name: media

    services:
      jellyfin:
        image: jellyfin/jellyfin:latest
        container_name: jellyfin
        restart: unless-stopped
        devices:
          - /dev/dri:/dev/dri
        ports:
          - "8096:8096"
        volumes:
          - /srv/apps/jellyfin:/config
          - /srv/data/media:/media
          - /srv/data/downloads:/downloads
        environment:
          - TZ=${timeZone}
          - JELLYFIN_PublishedServerUrl=http://server:8096
        group_add:
          - "${toString mediaGroup}"

      jellyseerr:
        image: fallenbagel/jellyseerr:latest
        container_name: jellyseerr
        restart: unless-stopped
        ports:
          - "5055:5055"
        volumes:
          - /srv/apps/arr-stack/jellyseerr:/app/config
        environment:
          - TZ=${timeZone}

      radarr:
        image: lscr.io/linuxserver/radarr:latest
        container_name: radarr
        restart: unless-stopped
        ports:
          - "7878:7878"
        volumes:
          - /srv/apps/arr-stack/radarr:/config
          - /srv/data:/data
        environment:
          - PUID=${toString userId}
          - PGID=${toString mediaGroup}
          - UMASK=002
          - TZ=${timeZone}

      sonarr:
        image: lscr.io/linuxserver/sonarr:latest
        container_name: sonarr
        restart: unless-stopped
        ports:
          - "8989:8989"
        volumes:
          - /srv/apps/arr-stack/sonarr:/config
          - /srv/data:/data
        environment:
          - PUID=${toString userId}
          - PGID=${toString mediaGroup}
          - UMASK=002
          - TZ=${timeZone}

      prowlarr:
        image: lscr.io/linuxserver/prowlarr:latest
        container_name: prowlarr
        restart: unless-stopped
        ports:
          - "9696:9696"
        volumes:
          - /srv/apps/arr-stack/prowlarr:/config
        environment:
          - PUID=${toString userId}
          - PGID=${toString mediaGroup}
          - UMASK=002
          - TZ=${timeZone}

      qbittorrent:
        image: lscr.io/linuxserver/qbittorrent:latest
        container_name: qbittorrent
        restart: unless-stopped
        ports:
          - "8080:8080"
          - "6881:6881"
          - "6881:6881/udp"
        volumes:
          - /srv/apps/arr-stack/qbittorrent:/config
          - /srv/data/downloads:/downloads
        environment:
          - PUID=${toString userId}
          - PGID=${toString mediaGroup}
          - UMASK=002
          - TZ=${timeZone}
          - WEBUI_PORT=8080
  '';

  systemd.tmpfiles.rules = [
    "d /srv/stacks/media 0755 root root -"
    "d /srv/apps/jellyfin 0755 ${toString userId} ${toString mediaGroup} -"
    "d /srv/apps/arr-stack/jellyseerr 0755 ${toString userId} ${toString mediaGroup} -"
    "d /srv/apps/arr-stack/radarr 0755 ${toString userId} ${toString mediaGroup} -"
    "d /srv/apps/arr-stack/sonarr 0755 ${toString userId} ${toString mediaGroup} -"
    "d /srv/apps/arr-stack/prowlarr 0755 ${toString userId} ${toString mediaGroup} -"
    "d /srv/apps/arr-stack/qbittorrent 0755 ${toString userId} ${toString mediaGroup} -"
    "d /srv/data/media 0775 ${toString userId} ${toString mediaGroup} -"
    "d /srv/data/downloads 0775 ${toString userId} ${toString mediaGroup} -"
    "L+ /srv/stacks/media/docker-compose.yml - - - - /etc/stacks/media/docker-compose.yml"
  ];
}
