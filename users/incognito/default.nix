# An account that lives in RAM. Its home directory is a tmpfs, so everything
# in it disappears the moment you log out or reboot, including anything you
# downloaded while you were in it.
#
# Imported by hosts/portable. To add it to another host, import ../../users/incognito.

{
  config,
  lib,
  pkgs,
  ...
}:

{
  users.users.incognito = {
    isNormalUser = true;
    description = "Incognito Session";

    # Same reason as users/user: the tmpfs below is owned by this number, so
    # leaving it to NixOS means an account that sorts before this one takes
    # 1000 and the home directory belongs to somebody else.
    uid = lib.mkDefault 1001;

    # No password: pick this session from the login screen and you are in.
    # There is nothing to steal afterwards, but also nothing to save, so this
    # is for throwaway work only.
    extraGroups = [
      "networkmanager"
      "video"
      "audio"
    ];
    hashedPassword = "";
  };

  # The home directory itself is the tmpfs. The uid is taken from the account
  # above, so this cannot drift out of step with it.
  fileSystems."/home/incognito" = {
    device = "tmpfs";
    fsType = "tmpfs";
    options = [
      "mode=0700"
      "uid=${toString config.users.users.incognito.uid}"
      "size=4G"
    ];
  };

  # Unmount at logout rather than waiting for a reboot, so the RAM is actually
  # handed back.
  security.pam.services.incognito = {
    text = ''
      session optional pam_exec.so type=close_session log=/tmp/incognito_cleanup.log ${pkgs.util-linux}/bin/umount -l /home/incognito
    '';
  };
}
