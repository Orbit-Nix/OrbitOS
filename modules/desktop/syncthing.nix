# Optional Syncthing module.
# Disabled by default. Enable per-host and set your own user, devices, and folders.
{ config, lib, ... }:

let
  cfg = config.mySystem.syncthing;
in
{
  options.mySystem.syncthing = {
    enable = lib.mkEnableOption "Syncthing file sync";

    user = lib.mkOption {
      type = lib.types.str;
      default = "user";
      description = "User account Syncthing runs as.";
    };

    group = lib.mkOption {
      type = lib.types.str;
      default = "users";
      description = "Group Syncthing runs as.";
    };

    dataDir = lib.mkOption {
      type = lib.types.str;
      default = "/home/${cfg.user}";
      description = "Syncthing data directory.";
    };

    configDir = lib.mkOption {
      type = lib.types.str;
      default = "/home/${cfg.user}/.config/syncthing";
      description = "Syncthing config directory.";
    };

    guiAddress = lib.mkOption {
      type = lib.types.str;
      default = "127.0.0.1:8384";
      description = "GUI listen address.";
    };

    openDefaultPorts = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Open default Syncthing ports in the firewall.";
    };

    settings = lib.mkOption {
      type = lib.types.attrs;
      default = { };
      description = "Extra Syncthing settings merged into services.syncthing.settings.";
    };
  };

  config = lib.mkIf cfg.enable {
    services.syncthing = {
      enable = true;
      user = cfg.user;
      group = cfg.group;
      dataDir = cfg.dataDir;
      configDir = cfg.configDir;
      guiAddress = cfg.guiAddress;
      openDefaultPorts = cfg.openDefaultPorts;
      overrideDevices = lib.mkDefault false;
      overrideFolders = lib.mkDefault false;
      settings = cfg.settings;
    };

    systemd.services.syncthing.environment.STNODEFAULTFOLDER = "true";
  };
}
