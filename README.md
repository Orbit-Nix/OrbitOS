# ❄️ OrbitOS

NixOS made easy. Beginner-friendly, multi-host, super modular and feature full flake-based NixOS config

> [!WARNING]
> The example hosts ship placeholder hardware, an example password and stock
> example secrets, so nothing here is ready to boot untouched. And while the
> desktop path is well trodden, the server role is the least finished part of
> the template, mostly because of Authelia. Read
> [`docs/MODULES.md`](docs/MODULES.md) before you point it at anything you'd mind losing.

---

## ✨ Key Features

### Core & System
* **Everything Is Modular!:** Everything is modularized in different files so removing or adding a feature, user, or app is as easy as editing your host's `default.nix`.
* **Modular Hardware Profiles:** No more hours of fiddling around trying to get NVIDIA drivers running. Simply drop-in modular CPU and GPU hardware profiles from `modules/hardware/`.
* **Orbit CLI Tool:** [Orbit-CLI](https://github.com/Orbit-Nix/orbit-cli) pre-installed and ready to go out the box.
* **Unified Secrets Management:** Encryptable secrets (such as SSH keys and soon to come WiFi passwords) to be synced across all hosts using a passphrase. The archive is git ignored and only ever written when you ask for it.
* **Modern CLI Utilities:** Ships with fast, Rust-based alternatives for classic tools, automatically aliased for a seamless transition.
* **Unattended Upgrades:** Machines patch themselves daily, from your live config, so one you forget about for a month doesn't quietly rot.

### Desktop & Experience
* **Hyprland Shells Switcher:** Seamlessly & quickly switch between different popular Hyprland shells/dotfiles via `orbit shell`.
* **Dynamic Material Cursors:** Cursors dynamically adapt to wallpaper palettes across Hyprland, GTK3/4, Qt, and X11 in all 3 desktop shells.
* **Native Android Integration:** KDE Connect, RQuickShare, LocalSend, and more tools are available natively to integrate your PC and smartphone seamlessly.
* **Local AI Made Easy:** Optional Ollama module for local LLMs, with GUI options, ready to go if your GPU supports it. NVIDIA only right now, so it ships commented out rather than enabled.
* **Gaming Ready:** Configurable system-wide gaming apps, Minecraft launchers and built-in controller support pre-configured.

### Networking & Remote
* **Remote Desktop Host:** Use your most powerful machine from anywhere via moonlight|sunshine & Tailscale by setting it as a remote desktop host.
* **Remote Desktop Client:** Add a boot entry to your laptop or any portable machine to directly access the remote desktop host with no extra bloat or hassle.
* **Tailscale WoL Relay:** A worked `wake-pc` alias example in `modules/core`, so waking a sleeping machine from your phone is a case of filling in a hostname and a MAC address.
* **Homeserver Support:** Integrated Docker containers of some of the most helpful tools to get you started with self-hosting, including easy user management powered by Authelia.

### Flexibility & Security
* **Incognito User:** Doing sus activity? Use Incognito on a system level. User session is entirely loaded into RAM and the second you log out or reboot, everything gets erased.
* **Portable USB:** Install the portable host with universal hardware profiles on a USB drive and have your own configs anywhere, anytime, any-host!
* **Easy User Management:** User accounts and their respective desktop/service environments live under `users/`, allowing any host to reference only the users it needs.

---

## 🖥️Example Hosts

| Host       | Purpose                 | Notes              |
|:-----------|:------------------------|:-------------------|
| `Laptop`   | Light & Remote desktop  | Can be used to remotely a more powerful `Desktop` machine  |
| `Desktop`  | Gaming & Workstation    | Can be used as a remote host from anywhere in the world    |
| `Server`   | Server & WoL Relay      | Is headless and made to run 24/7, uses docker and dockhand |
| `Portable` | Portable / General      | A persistent USB stick you can plug into any machine       |

---

## 📁 Repository Structure

```
/OrbitOS/
├── .github/                # CI: builds every host, and opens weekly flake update PRs
│   └── workflows/
├── config/                 # User apps/tools dotfiles
│   ├── cursor/             # Wallpaper-matching Material design mouse cursor
│   ├── fish/               # Fish shell configuration
│   ├── gtk-3.0/            # GTK 3 custom stylesheets
│   ├── gtk-4.0/            # GTK 4 custom stylesheets
│   ├── hypr/               # Hyprland blur configuration
│   ├── kitty/              # Kitty terminal configuration
│   ├── nixpkgs/            # Nixpkgs configuration
│   └── starship/           # Starship prompt configuration
├── docs/
│   └── MODULES.md          # What every module, host and file does, and how to edit it
├── flake.nix               # Flake inputs, outputs, and system definitions
├── hosts/                  # Per-host NixOS machine definitions
│   ├── laptop/             # Light & remote desktop client
│   ├── desktop/            # Gaming & workstation, remote desktop host
│   ├── server/             # Headless, 24/7, runs the Docker stacks
│   └── portable/           # USB stick that works on any machine
├── modules/                # Modular system & hardware configurations
│   ├── core/               # Base system, OpenSSH, nh, and networking
│   ├── desktop/
│   │   ├── default.nix     # GDM, Hyprland, PipeWire, portals & fonts
│   │   ├── app-configs/    # Per-app dotfiles (fish, gtk, hypr, kitty, etc)
│   │   ├── app-configs.nix # Modular app layer & overwrite engine (for dotfiles above)
│   │   ├── apps.nix        # System-wide GUI apps and tools
│   │   ├── assets/         # Wallpapers and media
│   │   ├── gaming.nix      # System-wide gaming apps & launchers + controller support
│   │   ├── ollama.nix      # Ollama local LLM server and GUI for local AI
│   │   ├── remote-desktop/ # Sunshine streaming host & Moonlight client
│   │   ├── shells.nix      # NixOS-level desktop shell module (mySystem.desktop.shell)
│   │   └── shells/         # Modular Desktop Shells (end4-pC, midnight, dms, ii-vynx, noctalia)
│   ├── hardware/           # Modular CPU and GPU hardware profiles + Swap & ZRAM config
│   ├── roles/              # Server and workstation role profiles
│   └── services/           # Docker stacks, filesystem, restic, and users
│       └── stacks/         # Modular Docker Compose stacks
├── pkgs/                   # Custom packages (git ignored, yours to fill)
├── secrets/
│   └── .gitkeep            # Where `orbit secrets store` puts your encrypted ~/.ssh
└── users/                  # Modular user accounts & user environments
    ├── incognito/          # Ephemeral user that only gets loaded in RAM, leaving no trace behind.
    ├── dev/                # Second, non-sudo account for work that shouldn't touch your own
    └── user/               # The primary user (NixOS account & Home Manager environment)
```

---


## 🚀 Quick Install

OrbitOS is built and installed with [Orbit-CLI](https://github.com/Orbit-Nix/orbit-cli),
and the guide for it lives with the CLI, so it stays accurate as the CLI moves:

### **[📚 Build and Install OrbitOS](https://github.com/Orbit-Nix/orbit-cli/blob/main/INSTALLOS.md)**

It walks you from a bare machine to a *working* OrbitOS, and it covers exactly
as much editing as that needs: your username and password, generating hardware
config, picking the CPU and GPU modules for the machine in front of you, and
installing with `nixos-install` or `orbit install`.

> [!NOTE]
> There is no interactive builder yet, so getting a working install still means
> forking this repo and editing it by hand, but it's modular and commented, so
> it shouldn't be hard. Don't let it scare you though.

Once you're in Orbit, everything else is documented per file and per module in
[`docs/MODULES.md`](docs/MODULES.md) — what each one does, and when you're
expected to change it.