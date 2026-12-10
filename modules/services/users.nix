# Groups and extra group membership for a server.
#
# The groups here have to line up with the directory ownership in
# ./filesystem.nix. Change one and you have to change the other.

{ username, ... }:

{
  # --- GROUPS ---------------------------------------------------------------
  # media owns the media and download directories under /srv/data. The gid is
  # 1050 and the container configs in ./stacks use it as PGID, so if you
  # change it, change PGID= in ./stacks/media.nix too.
  users.groups.media = {
    gid = 1050;
  };
  users.groups.pocketbase = { };

  # --- YOUR ACCOUNT ON A SERVER --------------------------------------------
  # On top of the groups in ../../users/user/default.nix. docker is for the
  # Docker socket, media and storage are for writing to /srv.
  users.users.${username}.extraGroups = [
    "media"
    "pocketbase"
    "docker"
    "storage"
    "video"
  ];
}
