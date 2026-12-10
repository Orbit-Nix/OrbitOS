# Docker, the command line tools around it, and Dockhand as a web dashboard.
#
# The stacks in ./stacks are plain Compose files, started by systemd units in
# ./stacks/default.nix. This module is just the engine they run on.

{ username, pkgs, ... }:

{
  # --- DOCKER ENGINE -------------------------------------------------------
  virtualisation.docker = {
    enable = true;

    # Delete stopped containers, unused images and volumes every week.
    autoPrune = {
      enable = true;
      dates = "weekly";
      flags = [
        "--all"
        "--volumes"
      ];
    };

    # Bounded logs. Without this a chatty container fills the disk.
    daemon.settings = {
      "log-driver" = "json-file";
      "log-opts" = {
        "max-size" = "10m";
        "max-file" = "3";
      };
      # Containers survive a daemon restart instead of stopping with it.
      "live-restore" = true;
    };
  };

  # So you can run docker without sudo.
  users.users.${username}.extraGroups = [ "docker" ];

  environment.systemPackages = with pkgs; [
    docker-compose
    lazydocker
    ctop
  ];

  # --- DOCKHAND, A WEB DASHBOARD FOR YOUR STACKS ----------------------------
  virtualisation.oci-containers = {
    backend = "docker";
    containers = {
      dockhand = {
        image = "fnsys/dockhand:latest";
        autoStart = true;
        ports = [
          "3000:3000"
        ];
        # Reads the Docker socket, so it can see every other container.
        volumes = [
          "/var/run/docker.sock:/var/run/docker.sock"
          "/var/lib/dockhand/data:/app/data"
          "/srv/stacks:/app/data/stacks"
          "/srv/stacks:/stacks"
        ];
        environment = {
          TZ = "UTC";
        };
      };
    };
  };
}
