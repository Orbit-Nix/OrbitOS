{ pkgs, username ? "user", ... }:

{
  # --- SERVER GROUPS ---
  users.groups.media = { };
  users.groups.pocketbase = { };

  # --- PRIMARY USER PERMISSIONS ---
  users.users.${username}.extraGroups = [
    "media"
    "pocketbase"
    "docker"
    "storage"
    "video"
    "render"
  ];
}
