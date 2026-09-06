{ pkgs, inputs, lib, username ? "user", ... }:

{
  imports = [
    ./hardware/default.nix
    ./rebuild.nix
  ];

  # --- SSH SERVER & CLIENT INFRASTRUCTURE ---
  services.openssh = {
    enable = true;
    settings = {
      PasswordAuthentication = false;
      PermitRootLogin = "no";
      KbdInteractiveAuthentication = false;
    };
    openFirewall = true;
  };

  programs.ssh = {
    extraConfig = ''
      Host *
        IdentityFile ~/.ssh/id_ed25519
        IdentityFile ~/.ssh/id_rsa

      # Example host configurations:
      # Host myserver
      #   HostName 192.168.1.100
      #   User ${username}
      #   ForwardAgent yes
    '';
  };

  # --- DISK MANAGEMENT & AUTOMOUNT (SERVER + DESKTOP) ---
  services.udisks2.enable = true;
  services.gvfs.enable = true;
  programs.fuse.userAllowOther = true;

  # Allow wheel group users and automount services to mount/eject disks without password prompts
  security.polkit.enable = true;
  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if ((action.id == "org.freedesktop.udisks2.filesystem-mount" ||
           action.id == "org.freedesktop.udisks2.filesystem-mount-system" ||
           action.id == "org.freedesktop.udisks2.filesystem-mount-other-seat" ||
           action.id == "org.freedesktop.udisks2.encrypted-unlock" ||
           action.id == "org.freedesktop.udisks2.eject-media" ||
           action.id == "org.freedesktop.udisks2.power-off-drive") &&
          subject.isInGroup("wheel")) {
        return polkit.Result.YES;
      }
    });
  '';

  # --- FILESYSTEM DRIVERS & CORE CLI PACKAGES ---
  programs.nix-ld.enable = true;
  environment.systemPackages = with pkgs; [
    # Automount & Filesystem support
    udiskie
    ntfs3g
    exfatprogs
    dosfstools
    cifs-utils
    sshfs
    davfs2
    rclone

    # CLI tools
    git
    micro
    zoxide
    fastfetch
    bat
    age
    trashy
    btop
    fd
    home-manager
    wget
    curl
    jq
    socat
    tailscale
    wakeonlan
  ];


  # --- BOOT & NIX SYSTEM SETTINGS ---
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  nixpkgs.config.allowUnfree = true;
  nixpkgs.overlays = [
    (final: prev: {
      gnome-icon-theme = final.adwaita-icon-theme;
    })
  ];

  time.timeZone = lib.mkDefault "UTC";
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "us";

  system.autoUpgrade.enable = true;
  system.autoUpgrade.dates = "daily";
  system.autoUpgrade.flake = inputs.self.outPath;
  nix.settings.auto-optimise-store = true;
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  # --- NIX HELPER (NH) ---
  programs.nh = {
    enable = true;
    flake = lib.mkDefault "/etc/nixos";
    clean = {
      enable = true;
      extraArgs = "--keep 5 --keep-since 7d";
    };
  };

  # --- NETWORKING BASE ---
  networking.networkmanager.enable = true;
  networking.firewall.enable = false;
  services.tailscale.enable = true;

  # --- SHELLS ---
  programs.fish.enable = true;

  # Example Wake-on-LAN alias:
  # environment.shellAliases = {
  #   wake-pc = "ssh server 'wakeonlan 00:11:22:33:44:55'";
  # };
}
