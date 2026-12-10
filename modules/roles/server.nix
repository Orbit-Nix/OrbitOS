# What makes a machine behave like a server rather than a desktop: it never
# sleeps, it stays reachable, and it is tuned for containers and long uptimes.
#
# Imported by server hosts only. The two values at the top are the ones you
# will actually want to change.

{ pkgs, lib, ... }:

let
  # Your local domain. Keep it in step with the one in
  # ../services/stacks/infra.nix, which is where the services answer on.
  domain = "home.arpa";

  # This machine's address on your LAN. Find it with: ip -br addr
  address = "192.168.1.10";
in
{
  # --- NEVER SLEEP ---------------------------------------------------------
  boot.kernelParams = [
    "consoleblank=60"
  ];

  systemd.targets.sleep.enable = false;
  systemd.targets.suspend.enable = false;
  systemd.targets.hibernate.enable = false;
  systemd.targets.hybrid-sleep.enable = false;

  # A closed lid on a server is not a request to sleep. The power button still
  # shuts it down, so a mistake is one press to recover from.
  services.logind.settings = {
    Login = {
      HandleSuspendKey = "ignore";
      HandleHibernateKey = "ignore";
      HandleLidSwitch = "ignore";
      HandleLidSwitchExternalPower = "ignore";
      HandlePowerKey = "poweroff";
    };
  };

  # --- KERNEL AND NETWORK TUNING -------------------------------------------
  boot.kernel.sysctl = {
    # Containers open a lot of files and watch a lot of paths
    "fs.inotify.max_user_watches" = 524288;
    "fs.inotify.max_user_instances" = 1024;
    "fs.file-max" = 2097152;

    # Deeper accept queues, for a lot of simultaneous connections
    "net.core.somaxconn" = 4096;
    "net.core.netdev_max_backlog" = 4096;

    # Routing, so this machine can be a Tailscale subnet router or exit node
    # and so Docker's bridge networks work
    "net.ipv4.ip_forward" = 1;
    "net.ipv6.conf.all.forwarding" = 1;
  };

  # --- TAILSCALE ------------------------------------------------------------
  # Reachable from anywhere through your tailnet, no port forwarding needed.
  # To share your LAN with the tailnet as well, uncomment the routes line and
  # put your own subnet in:
  #   "--advertise-routes=192.168.1.0/24"
  services.tailscale.extraSetFlags = [
    "--advertise-exit-node"
    #"--advertise-routes=192.168.1.0/24"
    "--accept-routes=true"
  ];

  # --- LOCAL DNS ------------------------------------------------------------
  # Resolves the local domain to this machine, so names work on the LAN and
  # over Tailscale without editing /etc/hosts on anything.
  services.dnsmasq = {
    enable = true;
    settings = {
      bind-dynamic = true;
      address = [
        "/server.${domain}/${address}"
      ];
    };
  };

  # --- STORAGE AND DISK HEALTH ----------------------------------------------
  services.fstrim = {
    enable = true;
    interval = "weekly";
  };

  services.smartd = {
    enable = true;
    autodetect = true;
  };

  # --- SERVER CLI TOOLS -----------------------------------------------------
  environment.systemPackages = with pkgs; [
    tmux
    screen
    ncdu
    duf
    iotop
    iftop
    iperf3
    nethogs
    hdparm
  ];
}
