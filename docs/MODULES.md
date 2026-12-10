# Modules

What every file in OrbitOS does, and when you are expected to change it. This is
the reference, not a tutorial. To get a machine installed in the first place,
start with **[INSTALLOS.md](https://github.com/Orbit-Nix/orbit-cli/blob/main/INSTALLOS.md)**,
which covers exactly as much editing as a working install needs.

## How a host is put together

A host is one file, `hosts/<name>/default.nix`, listing the modules it imports.
Nothing else in the tree needs editing to add a machine, and `flake.nix` only
gains one line per host.

```
flake.nix                  gives every module the `username` and `inputs` arguments
hosts/<name>/default.nix   the imports, and anything specific to that machine
  ../../modules/core       SSH, shell, packages, Tailscale, the rebuild command
  ../../modules/hardware   one CPU module, one GPU module
  ../../users/<name>       accounts, and for the primary one the desktop
```

The layering rule: if a setting should differ between devices, it belongs in
the host file or in a role, not in `core`. That's the part which is true
everywhere, and the reason it stays readable.

---

## The example hosts

Four machines, four files, none of them required. Delete the ones you don't
have, from `nixosConfigurations` in `flake.nix` and from the `host:` list in
`.github/workflows/build.yml`.

| Host | Shape | Notable imports |
| :--- | :--- | :--- |
| `laptop` | Hybrid NVIDIA laptop you carry around | `swap.nix`, `remote-desktop/client.nix` |
| `desktop` | Single GPU workstation, streamed *from* | `swap.nix`, `remote-desktop/host.nix` |
| `server` | Headless, 24/7, runs the stacks | `roles/server.nix`, `services`, `users/dev` |
| `portable` | USB stick, no fixed hardware | `universal-*` hardware, `users/incognito` |

Three things differ between them beyond the imports: `networking.hostName`, the
apps and gaming lists under `mySystem`, and `mySystem.desktop.shell`, which is
the shell that starts when you log in. Everything else is inherited.

`laptop`, `desktop` and `server` each import a `hardware-configuration.nix` from
their own directory, generated on the machine itself with
`sudo nixos-generate-config --dir hosts/<name>`. The ones in the repo are
placeholders that fail to mount `/` on purpose. `portable` needs none, it uses
`universal-hardware-configuration.nix` and the universal CPU and GPU modules, so
it's the one host you can install without touching the target machine first.

Adding your own is a directory and a line:

```nix
# flake.nix
nixosConfigurations.mymachine = mkHost guiModules ./hosts/mymachine;
```

---

## `modules/core`

| File | What it does | Change it when |
| :--- | :--- | :--- |
| `default.nix` | SSH server and client, fish, the base package list, systemd-boot, locale, timezone, NetworkManager, Tailscale, nh, unattended upgrades | always: timezone, locale, keymap, and the SSH host aliases at the bottom |
| `rebuild.nix` | An `nh` wrapper with ssh backing up features, only kept for testing and you should use orbit-cli instead | you use it and keep your config somewhere other than `/etc/nixos` |

`default.nix` also imports `../hardware`, so every machine gets the hardware
base whether or not the host file says so.

Two values in it are paths, and they have to agree with each other and with
reality: `programs.nh.flake` and `system.autoUpgrade.flake`. The auto-upgrade
one has to point at your *live* config. Pointing it at a pinned store copy
means it rebuilds the configuration you had the day you built, and quietly
ignores everything you have changed since.

`modules/system/tty.nix` is an optional console upgrade: a large Terminus font,
framebuffer kernel params, and a `ttmux` user service so TTY sessions survive.
Import it in a host file only if you want it.

The `wake-pc` alias at the bottom is a commented example of Wake-on-LAN over a
Tailscale relay. Uncomment it, put your server's hostname in the `ssh` call and
the target's MAC address in the `wakeonlan` call.

---

## `modules/hardware`

`default.nix` is the base every machine gets: firmware, graphics, fwupd, trim,
smartd, power profiles, Bluetooth, and the diagnostic tools.

The rest are one per thing, and a host imports the ones that describe it:

| File | For |
| :--- | :--- |
| `amd-cpu.nix`, `intel-cpu.nix` | the processor, microcode and KVM |
| `universal-cpu.nix` | any CPU at all, for a machine you can't pin down |
| `amd-gpu.nix` | AMD Radeon GPUs |
| `intel-integrated.nix` | Intel iGPUs |
| `intel-arc.nix` | Intel Arc GPUs |
| `nvidia-desktop.nix` | NVIDIA Turing and newer GPUs |
| `nvidia-hybrid.nix` | laptops with NVIDIA Optimus GPUs (uses PRIME offload) |
| `nvidia-legacy.nix` | NVIDIA GPUs older than Turing |
| `universal-gpu.nix` | any GPU at all, for a machine you can't pin down |
| `universal-hardware-configuration.nix` | a `hardware-configuration.nix` that works on any machine |
| `swap.nix` | zram, swapfile, and earlyoom |

Two things worth knowing before you touch them:

- `nvidia-hybrid.nix` hardcodes the PRIME bus IDs. Check them against
  `lspci | grep -E 'VGA|3D'` and correct them in your `hardware-configuration.nix`.
- `swap.nix` sets `vm.swappiness = 180`, which is high on purpose. zram is
  compressed RAM, so using it is close to free and the disk swapfile behind it
  is the thing you are trying not to touch.

---

## `modules/roles`

`server.nix` is what you use on homeservers. Makes the machine never sleep (even
with closed lid), turns on forwarding, Tailscale can advertise routes, dnsmasq
answers for the local domain, and fstrim and smartd run.

Two values at the top: the domain, and this machine's address. The domain has to
match the one in `modules/services/stacks/infra.nix`, and the address is what
`wake-pc` and the reverse proxy assume this box is at.

> [!NOTE]
> Server configs are still kinda broken, specifically cuz of authelia. Usage of
> OrbitOS on a server is currently not advised unless you know what you're doing.

---

## `modules/desktop`

| File | What it does |
| :--- | :--- |
| `default.nix` | GDM, Hyprland, PipeWire, portals, fonts, and the cursor theme the dotfiles need |
| `apps.nix` | Package dictionaries. A host picks from them, it never writes package lists |
| `gaming.nix` | The same idea for launchers, GameMode, Gamescope, controllers |
| `app-configs.nix` | The engine that copies `config/` into your home directory |
| `app-configs/` | Defines how different app configs should be deployed |
| `shells.nix` | Declares `mySystem.desktop.shell`, the option a host sets |
| `shells/` | The shells, and the switcher that starts the active one |
| `remote-desktop/` | Sunshine host, Moonlight client |
| `ollama.nix` | Local models. NVIDIA only, and not imported by any example host |
| `syncthing.nix` | Optional Syncthing sync. Off by default, set user/devices/folders per host |
| `waydroid/minimal.nix`, `waydroid/gaming.nix` | Optional Waydroid Android runner. Import to enable, gaming adds ARM translation and `play-android` |
| `assets/Wallpapers` | Copied to `~/Pictures/Wallpapers`, sampled by the cursor script |

`apps.nix` and `gaming.nix` are dictionaries, not lists. Adding a package means
adding one line to the right dictionary in the file; adding a new dictionary
means declaring a new option. A name that does not exist fails the build and
tells you what is allowed, which is the point.

`ollama.nix` is opt-in. Uncomment it in a host file to get it, and note it pulls
`ollama-cuda`, so it's NVIDIA only right now.

`app-configs.nix` has two strategies, `layer` and `overwrite`, set per
application in `app-configs/`. Layering is the default and the safer one: your
files land in a subdirectory the application already reads, so deleting yours
brings the upstream behaviour back. Overwriting replaces the whole config
directory and removes the upstream file of the same name first, which is what
`starship` and `cursor` use because half a prompt is worse than none.

`remote-desktop/client.nix` is a specialisation. It adds a special bootloader
entry with each rebuild that when booted into, wakes the remote-desktop host and
loads you into a moonlight client connected to that host directly.

The shells in `shells/` are `end4-pC`, `midnight`, `dms`, `ii-vynx` and
`noctalia`, plus `none` for bare Hyprland. `illogical-impulse` is accepted as an
alias for `end4-pC` and `caelestia` as an alias for `midnight`.

`app-configs/` includes `driftwm` and `fastfetch` alongside the original set.
Both use the `overwrite` strategy: driftwm reads `config/driftwm/orbitos/` and
fastfetch reads `config/fastfetch/`.

---

## `modules/services`

| File | What it does |
| :--- | :--- |
| `docker.nix` | The Docker engine, weekly pruning, bounded logs, Dockhand as a dashboard |
| `filesystem.nix` | Every directory under `/srv`, created on boot by tmpfiles |
| `users.nix` | The `media` and `pocketbase` groups, and your groups on a server |
| `restic.nix` | A restic server for other machines to back up to. Off by default |
| `stacks/` | The Compose files, and a systemd unit for each |

### `stacks/`

| Stack | Runs | Ports |
| :--- | :--- | :--- |
| `infra` | nginx, Authelia, self signed certificates | 80, 443, 9091 |
| `media` | Jellyfin, Jellyseerr, Radarr, Sonarr, Prolorr, qBittorrent | 5055, 7878, 8989, 9696, 8080, 8096, 6881 |
| `cloud` | Vaultwarden, Pydio Cells, Immich, Hoarder | 2283, 3030, 8082, 8085 |
| `dev` | Gitea, PocketBase, it-tools, Homepage, Uptime Kuma | 2222, 3001, 3002, 8083, 8084, 8090 |

The layout is fixed and the same on every host:

```
/srv/stacks/<name>/docker-compose.yml   the file systemd runs
/srv/infra                              configuration the reverse proxy reads
/srv/apps/<name>                        state and databases
/srv/data                               media, downloads, backups
```

`/srv/stacks` holds symlinks into `/etc/stacks`, because the Compose files live
in the nix store and the containers need a stable path that survives a rebuild.

`default.nix` gives each stack a systemd unit with `restartTriggers` on its
Compose file, so a rebuild that changes a stack restarts that stack and leaves
the rest alone. To add one: write the file, add it to the imports, copy a unit.
Units allow 600s to start and 180s to stop, because a first `compose up` that
pulls images takes longer than the systemd default.

`stacks/homepage-icons/` holds SVG icons for the Homepage dashboard. The dev
stack mounts `/srv/apps/homepage/icons` read-only into the container. Copy the
SVG files there once (`cp stacks/homepage-icons/*.svg /srv/apps/homepage/icons/`)
if you want the local icons instead of remote ones.

### Things that have to agree

- `users.nix` sets the `media` group to 1050. `stacks/media.nix` uses the same
  number as `PGID`. Change one, change the other.
- `filesystem.nix` creates `/srv/data` owned by that group. Move it and the
  containers lose write access.
- `roles/server.nix` and `stacks/infra.nix` both hold the domain.
- `stacks/infra.nix` expects Homepage on 8083 and Uptime Kuma on 3002. Remove
  either and remove its `server` block too.
- `stacks/cloud.nix` has a `POSTGRES_PASSWORD=CHANGE_ME` for Immich. It is a
  placeholder, and the build will not remind you.

---

## `users/`

| Directory | What it is |
| :--- | :--- |
| `user/` | The primary account you'd use. `default.nix` is the system half, `home.nix` the desktop half |
| `dev/` | A second account with no sudo and no desktop, for work that should not touch your own |
| `incognito/` | An account whose home directory is a tmpfs, wipes at logout. Used by `hosts/portable` |

`username` in `flake.nix` names the directory Home Manager is wired to. Rename
the directory and change that line together, or Home Manager will look for a
directory that is not there.

`user/default.nix` pins the uid to 1000, and `incognito` to 1001, rather than
letting NixOS assign them: 1000 is what the containers write files as, and the
incognito tmpfs is owned by the number in the file. A second account whose name
sorts before `user` would otherwise take 1000 and quietly break the mounts.

`user/home.nix` adds in the shells, the dotfile engine, GTK, Qt, the icon theme
and the wallpapers, and sets `orbitos.desktop.shell` from whatever the host asked
for.

---

## `config/`

Dotfiles, deployed by `modules/desktop/app-configs.nix`. Two strategies per
application, and the subdirectory is the profile name, `orbitos` by default:

```
config/hypr/orbitos/*.conf     →  ~/.config/hypr/custom/
config/kitty/orbitos/kitty.conf →  ~/.config/kitty/orbitos/
config/fish/conf.d/*.fish      →  ~/.config/fish/conf.d/
config/starship/*              →  ~/.config/starship/   (overwrite)
```

Hyprland and Kitty get special treatment worth knowing about. Hyprland's runtime
files, `monitors.conf` and the like, are backed up before the shell's dotfiles
overwrite anything and restored afterwards, so a monitors config set with nwg
survives rebuilds. Kitty gets an `include` line added to its `kitty.conf` the
first time, which is what makes layering work without editing the upstream file.

Files are copied, not symlinked, so you can edit them on a live machine. That
also means an edit is overwritten on the next activation, and it does not need
rebuilding, which is the point.

---

## `pkgs/`

Git ignored apart from its `.gitkeep`, and empty on purpose. Drop a `.nix` file
in here and import it from a host to override or add a package without editing
the shared modules. Nothing reads this directory until you write a host that
does.

---

## `secrets/`

Git ignored apart from its `.gitkeep`, which is tracked so the directory survives
a fresh clone. This is where `orbit secrets store` writes the age-encrypted
archive of `~/.ssh`, and where `orbit secrets restore` reads it from. That is
what lets every host share one SSH identity, and it's how `orbit rebuild` offers
to restore your keys on a machine that has none.

The archive is created by you running `store`, never by a build, and it never
belongs in git. `orbit` looks in the config it was pointed at first, then
`/orbitos`, then `/etc/nixos`.

---

## The values you will want to change

| Value | Where | Currently |
| :--- | :--- | :--- |
| Username | `flake.nix` | `user` |
| Password, SSH key | `users/user/default.nix` | `nixos`, empty |
| Timezone, locale, keymap | `modules/core/default.nix` | `UTC`, `en_US.UTF-8`, `us` |
| Config path | `modules/core/default.nix` (`nh.flake`, `autoUpgrade.flake`), `rebuild.nix` | `/etc/nixos` |
| Desktop shell | each GUI host | `end4-pC` |
| Domain | `modules/roles/server.nix`, `stacks/infra.nix` | `home.arpa` |
| Server address | `modules/roles/server.nix` | `192.168.1.10` |
| Authelia secrets and hash | `stacks/infra.nix` | placeholders, generated from a fixed string |
| Immich database password | `stacks/cloud.nix` | `CHANGE_ME` |
| Media group id | `services/users.nix`, `stacks/media.nix` | `1050` |
| Stream target | `desktop/remote-desktop/client.nix` | `server`, `00:11:22:33:44:55` |

Authelia may break, it's still being worked on.
