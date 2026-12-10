# Your primary account. This is the account you log into on a desktop host.
#
# Two things you must change before your first build:
#   1. the password
#   2. the SSH key
#
# To use a different account name, rename this directory and set `username` in
# flake.nix to match. To add a second person, copy this directory, change the
# name, and import it from the hosts that person should use.

{ pkgs, lib, ... }:

{
  users.users.user = {
    isNormalUser = true;
    description = "user";

    # Pinned to 1000 rather than left to NixOS, which hands out the lowest free
    # number in alphabetical order. With another account whose name sorts
    # before "user", this one would stop being 1000, and 1000 is what the
    # containers in ../../modules/services/stacks write files as.
    uid = lib.mkDefault 1000;

    # networkmanager: wifi and ethernet
    # wheel:          sudo, and polkit prompts
    # video, audio:   hardware access
    # storage:        removable disks
    extraGroups = [
      "networkmanager"
      "wheel"
      "video"
      "audio"
      "storage"
    ];

    # A readable password so you can log in on the very first boot.
    # Replace it before this machine goes anywhere near a network:
    #   mkpasswd -m sha-512
    # then swap the line above for:
    #   hashedPassword = "<the hash it printed>";
    initialPassword = "nixos";

    # Your public key, so you can log in without typing a password.
    #   ssh-keygen -t ed25519        # once, on the machine you log in from
    #   cat ~/.ssh/id_ed25519.pub   # paste the output in the list below
    openssh.authorizedKeys.keys = [
      # "ssh-ed25519 AAAA... you@laptop"
    ];
  };
}
