# Loads every stack in this directory and gives each one a systemd unit, so
# `docker compose up -d` happens on boot instead of you remembering to do it.
#
# To add a stack of your own:
#   1. write ./stacks/mystack.nix with a docker-compose.yml and the tmpfiles
#      rules for its directories, then add it to the imports below
#   2. copy one of the units below, rename it, and point it at /srv/stacks/mystack
# The restartTriggers line is what makes the unit restart when the Compose file
# changes on a rebuild.

{ config, pkgs, ... }:

{
  imports = [
    ./infra.nix
    ./media.nix
    ./cloud.nix
    ./dev.nix
  ];

  systemd.services.docker-compose-infra = {
    description = "Docker Compose Infrastructure Stack";
    after = [ "docker.service" ];
    requires = [ "docker.service" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = "yes";
      TimeoutStartSec = "600s";
      TimeoutStopSec = "180s";
      WorkingDirectory = "/srv/stacks/infra";
      ExecStart = "${pkgs.docker-compose}/bin/docker-compose up -d";
      ExecStop = "${pkgs.docker-compose}/bin/docker-compose down";
      Restart = "on-failure";
      RestartSec = "10s";
    };
    restartTriggers = [ config.environment.etc."stacks/infra/docker-compose.yml".source ];
  };

  systemd.services.docker-compose-media = {
    description = "Docker Compose Media Stack";
    after = [
      "docker.service"
      "docker-compose-infra.service"
    ];
    requires = [
      "docker.service"
      "docker-compose-infra.service"
    ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = "yes";
      TimeoutStartSec = "600s";
      TimeoutStopSec = "180s";
      WorkingDirectory = "/srv/stacks/media";
      ExecStart = "${pkgs.docker-compose}/bin/docker-compose up -d";
      ExecStop = "${pkgs.docker-compose}/bin/docker-compose down";
      Restart = "on-failure";
      RestartSec = "10s";
    };
    restartTriggers = [ config.environment.etc."stacks/media/docker-compose.yml".source ];
  };

  systemd.services.docker-compose-cloud = {
    description = "Docker Compose Cloud Stack";
    after = [
      "docker.service"
      "docker-compose-infra.service"
    ];
    requires = [
      "docker.service"
      "docker-compose-infra.service"
    ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = "yes";
      TimeoutStartSec = "600s";
      TimeoutStopSec = "180s";
      WorkingDirectory = "/srv/stacks/cloud";
      ExecStart = "${pkgs.docker-compose}/bin/docker-compose up -d";
      ExecStop = "${pkgs.docker-compose}/bin/docker-compose down";
      Restart = "on-failure";
      RestartSec = "10s";
    };
    restartTriggers = [ config.environment.etc."stacks/cloud/docker-compose.yml".source ];
  };

  systemd.services.docker-compose-dev = {
    description = "Docker Compose Development Stack";
    after = [
      "docker.service"
      "docker-compose-infra.service"
    ];
    requires = [
      "docker.service"
      "docker-compose-infra.service"
    ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = "yes";
      TimeoutStartSec = "600s";
      TimeoutStopSec = "180s";
      WorkingDirectory = "/srv/stacks/dev";
      ExecStart = "${pkgs.docker-compose}/bin/docker-compose up -d";
      ExecStop = "${pkgs.docker-compose}/bin/docker-compose down";
      Restart = "on-failure";
      RestartSec = "10s";
    };
    restartTriggers = [ config.environment.etc."stacks/dev/docker-compose.yml".source ];
  };
}
