# Core. Everything a machine needs regardless of what it is used for: SSH,
# the shell, the base package set, boot loader, locale, networking, Tailscale.
#
# Imported by every host. If a setting should differ between devices,
# it does not belong here, it belongs in a module
# under ../desktop, ../roles or ../services.

{ config, lib, pkgs, inputs, ... }:

let
  gpartedAll = pkgs.gparted.override { withAllTools = true; };
in
{
  imports = [
    ../hardware
    ./rebuild.nix
  ];

  # --- SSH SERVER AND CLIENT ----------------------------------------------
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

      # Shortcuts for your own machines, so `ssh server` works from anywhere.
      # Keep the User line in step with `username` in flake.nix.
      #
      # Host server
      #   HostName 192.168.1.10
      #   User user
      #   ForwardAgent yes
      #
      # Host desktop
      #   HostName 192.168.1.20
      #   User user
      #   ForwardAgent yes
    '';
  };

  # --- FISH AND THE BASE PACKAGE SET ---------------------------------------
  programs.fish = {
    enable = true;
    interactiveShellInit = builtins.readFile ../../config/fish/config.fish;
    vendor = {
      functions.enable = true;
      completions.enable = true;
      config.enable = true;
    };
  };

  # The functions in config/fish/functions, so mkcd and y are available
  # everywhere without copying them into a profile.
  environment.etc."fish/functions".source = ../../config/fish/functions;

  programs.nix-ld.enable = true;
  environment.systemPackages = with pkgs; [
    # Orbit CLI, gives you `orbit shell <name>`
    inputs.orbit-cli.packages.${pkgs.stdenv.hostPlatform.system}.default

    # Fish plugins, matching config/fish/fish_plugins
    fishPlugins.autopair-fish
    fishPlugins.done
    fishPlugins.fzf-fish

    # Filesystem support
    ntfs3g
    exfatprogs
    dosfstools
    rsync
    btrfs-progs
    gpartedAll

    # CLI tools
    git
    gh
    micro
    zoxide
    tree
    fastfetch
    bat
    eza
    starship
    fzf
    atuin
    direnv
    yazi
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

  # --- BOOT AND SYSTEM SETTINGS -------------------------------------------
  boot.loader = {
    systemd-boot = {
      enable = true;
      configurationLimit = 10;
    };
    efi.canTouchEfiVariables = true;
  };

  nixpkgs.config.allowUnfree = true;
  nixpkgs.overlays = [
    (final: prev: {
      gnome-icon-theme = final.adwaita-icon-theme;
    })
  ];

  # Your timezone and keymap. `timedatectl list-timezones` has the full list.
  time.timeZone = "UTC";
  i18n.defaultLocale = "en_US.UTF-8";
  console.keyMap = "us";

  # Daily unattended upgrades, so a machine that has not been rebuilt in a while
  # still gets security patches. The path has to be the live config, the same
  # one nh.flake points at below: an auto-upgrade reading a pinned copy in the
  # nix store would rebuild the configuration you had on the day you built, and
  # quietly ignore everything you have changed since.
  system.autoUpgrade.enable = true;
  system.autoUpgrade.dates = "daily";
  system.autoUpgrade.flake = "/etc/nixos";
  nix.settings.auto-optimise-store = true;
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  # --- NIX HELPER (nh) ----------------------------------------------------
  # nh is what the `rebuild` command in ./rebuild.nix drives. Point `flake` at
  # wherever you keep this configuration if it is not /etc/nixos.
  programs.nh = {
    enable = true;
    flake = lib.mkDefault "/etc/nixos";
    clean = {
      enable = true;
      extraArgs = "--keep 5 --keep-since 7d";
    };
  };

  # --- NETWORKING ---------------------------------------------------------
  networking.networkmanager.enable = true;
  networking.firewall = {
    enable = true;
    # Tailscale's interface, so other machines on your tailnet can reach the
    # services you open up.
    trustedInterfaces = [ "tailscale0" ];
  };
  services.tailscale.enable = true;

  # --- EXAMPLES ------------------------------------------------------------
  # Wake a sleeping machine over SSH, using a relay that is already awake:
  #   lspci -nn | grep -i ethernet   # find the MAC address
  # environment.shellAliases = {
  #   wake-pc = "ssh server 'wakeonlan 00:11:22:33:44:55'";
  # };
}
