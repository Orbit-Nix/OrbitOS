# DEPRECATED in favor of orbit-cli, usage is not adviced. Only kept for testing
#
# The `rebuild` command, plus the two helpers that manage an encrypted copy
# of your SSH keys.
#
# `rebuild` wraps nh so you never have to remember the flags, and prints a
# package diff before it switches. Run it from your configuration directory:
#
#   rebuild              build and switch this machine
#   rebuild update       update flake inputs first, then build
#   rebuild dry          show what would change, change nothing
#   rebuild test         build and activate without touching the boot menu
#   rebuild laptop       build for another machine
#   rebuild clean        delete old generations
#
# The SSH helpers store your keys as one age-encrypted archive in secrets/.
# They are opt in: the archive is created by `backup-ssh`, never by the build.

{ pkgs, ... }:

let
  # Where the encrypted key archive lives. Matches `flake` in ./default.nix,
  # so change both if you keep your configuration somewhere other than
  # /etc/nixos.
  secretsArchive = "/etc/nixos/secrets/ssh.tar.age";

  restoreSshScript = pkgs.writeShellScriptBin "restore-ssh" ''
    set -e

    ARCHIVE="''${1:-${secretsArchive}}"
    TARGET_USER="''${SUDO_USER:-$USER}"
    TARGET_HOME=$(getent passwd "$TARGET_USER" 2>/dev/null | cut -d: -f6)
    TARGET_HOME="''${TARGET_HOME:-/home/$TARGET_USER}"

    if [ ! -f "$ARCHIVE" ]; then
      echo "error: encrypted SSH archive not found at: $ARCHIVE"
      exit 1
    fi

    echo "Restoring SSH keys for $TARGET_USER into $TARGET_HOME/.ssh from $ARCHIVE..."
    mkdir -p "$TARGET_HOME/.ssh"

    if ${pkgs.age}/bin/age -d "$ARCHIVE" | ${pkgs.gnutar}/bin/tar -xz -C "$TARGET_HOME/"; then
      chown -R "$TARGET_USER:users" "$TARGET_HOME/.ssh" 2>/dev/null || true
      chmod 700 "$TARGET_HOME/.ssh"
      chmod 600 "$TARGET_HOME/.ssh"/* 2>/dev/null || true
      chmod 644 "$TARGET_HOME/.ssh"/*.pub 2>/dev/null || true
      echo "SSH keys successfully restored to $TARGET_HOME/.ssh/"
    else
      echo "error: decryption failed or incorrect passphrase."
      exit 1
    fi
  '';

  backupSshScript = pkgs.writeShellScriptBin "backup-ssh" ''
    set -e

    ARCHIVE="''${1:-${secretsArchive}}"
    TARGET_USER="''${SUDO_USER:-$USER}"
    TARGET_HOME=$(getent passwd "$TARGET_USER" 2>/dev/null | cut -d: -f6)
    TARGET_HOME="''${TARGET_HOME:-/home/$TARGET_USER}"

    if [ ! -d "$TARGET_HOME/.ssh" ]; then
      echo "error: directory $TARGET_HOME/.ssh does not exist."
      exit 1
    fi

    echo "Backing up $TARGET_HOME/.ssh to $ARCHIVE..."
    echo "You will be prompted to set an age passphrase:"

    mkdir -p "$(dirname "$ARCHIVE")"
    ${pkgs.gnutar}/bin/tar -cz -C "$TARGET_HOME" .ssh | ${pkgs.age}/bin/age -p -o "$ARCHIVE"
    chmod 644 "$ARCHIVE"
    echo "Encrypted SSH archive saved to $ARCHIVE"
  '';

  rebuildScript = pkgs.writeShellScriptBin "rebuild" ''
        set -e

        show_help() {
          cat << 'EOF'
    OrbitOS Rebuilder

    Usage: rebuild [ACTION] [HOST] [update|--update|-u] [OPTIONS...]

    Actions:
      switch               Build and activate configuration (default)
      test                 Build and activate without adding to bootloader menu
      boot                 Build and add to bootloader menu without activating now
      build                Build system generation only
      dry, --dry, -d       Show what would change and package diffs without switching
      clean                Garbage collect older generations (nh clean all)
      help, --help, -h     Show this help message

    Options:
      [HOST]               Target host, one of the names in flake.nix
                           (laptop, desktop, portable, server).
                           Defaults to the current machine's hostname.
      update, --update, -u Update flake inputs before building
      --ask, -a            Prompt for confirmation before switching
      --show-trace         Show detailed Nix stack traces on evaluation error

    Helpers:
      backup-ssh           Encrypt ~/.ssh into secrets/ssh.tar.age with a passphrase
      restore-ssh          Decrypt secrets/ssh.tar.age back into ~/.ssh

    Examples:
      rebuild                      # Rebuild and switch this machine
      rebuild update               # Update flake inputs, then rebuild
      rebuild test                 # Test the configuration in this session
      rebuild dry                  # Preview package additions and upgrades
      rebuild desktop              # Build for another machine
      rebuild clean                # Delete old system generations
    EOF
          exit 0
        }

        ACTION="switch"
        DO_UPDATE=0
        HOST=""
        EXTRA_ARGS=()

        for arg in "$@"; do
          case "$arg" in
            help|--help|-h)
              show_help
              ;;
            switch|test|boot|build)
              ACTION="$arg"
              ;;
            dry|--dry|-d)
              ACTION="switch"
              EXTRA_ARGS+=("--dry")
              ;;
            clean)
              ACTION="clean"
              ;;
            update|--update|-u)
              DO_UPDATE=1
              ;;
            -*)
              EXTRA_ARGS+=("$arg")
              ;;
            *)
              # First bare word is the host, anything after that is passed to nh.
              if [ -z "$HOST" ]; then
                HOST="$arg"
              else
                EXTRA_ARGS+=("$arg")
              fi
              ;;
          esac
        done

        if [ "$ACTION" = "clean" ]; then
          echo "Running nh clean all..."
          exec ${pkgs.nh}/bin/nh clean all "''${EXTRA_ARGS[@]}"
        fi

        HOST="''${HOST:-$(hostname)}"

        if [ "$DO_UPDATE" -eq 1 ]; then
          echo "Updating flake inputs..."
          sudo ${pkgs.nix}/bin/nix flake update --flake .
        fi

        # Home Manager leaves .backup files behind when a file it manages is
        # replaced by hand. A stale one blocks the next activation.
        TARGET_USER="''${SUDO_USER:-$USER}"
        TARGET_HOME=$(getent passwd "$TARGET_USER" 2>/dev/null | cut -d: -f6)
        TARGET_HOME="''${TARGET_HOME:-/home/$TARGET_USER}"
        rm -f "$TARGET_HOME"/.config/gtk-3.0/*.backup "$TARGET_HOME"/.config/gtk-4.0/*.backup "$TARGET_HOME"/.config/matugen/templates/*/*.backup "$TARGET_HOME"/.config/fish/*.backup 2>/dev/null || true

        echo "Building and applying configuration ($ACTION) for: $HOST..."
        ${pkgs.nh}/bin/nh os "$ACTION" . -H "$HOST" "''${EXTRA_ARGS[@]}"

        if [ "$ACTION" = "switch" ] || [ "$ACTION" = "test" ]; then
          # Offer to restore SSH keys on a machine that has none, which is the
          # normal state right after installing.
          if [ -f "${secretsArchive}" ]; then
            if [ ! -f "$TARGET_HOME/.ssh/id_ed25519" ] && [ ! -f "$TARGET_HOME/.ssh/id_rsa" ] && [ ! -f "$TARGET_HOME/.ssh/id_ecdsa" ]; then
              echo ""
              echo "No SSH keys detected in $TARGET_HOME/.ssh/"
              echo "Found encrypted backup: ${secretsArchive}"
              read -p "Restore ~/.ssh now? [Y/n] " -r resp || resp="Y"
              if [[ "$resp" =~ ^([yY][eE][sS]|[yY]|"")$ ]]; then
                ${restoreSshScript}/bin/restore-ssh ${secretsArchive} || true
              fi
            fi
          fi

          # Pick up the new configuration without logging out.
          if pgrep -x Hyprland >/dev/null 2>&1 || [ -n "$HYPRLAND_INSTANCE_SIGNATURE" ]; then
            echo "Reloading Hyprland configuration..."
            if [ -n "$SUDO_USER" ] && [ "$SUDO_USER" != "root" ]; then
              TARGET_UID=$(id -u "$SUDO_USER" 2>/dev/null || echo "1000")
              sudo -u "$SUDO_USER" env XDG_RUNTIME_DIR="/run/user/$TARGET_UID" ${pkgs.hyprland}/bin/hyprctl reload >/dev/null 2>&1 || ${pkgs.hyprland}/bin/hyprctl reload >/dev/null 2>&1 || true
            else
              ${pkgs.hyprland}/bin/hyprctl reload >/dev/null 2>&1 || true
            fi
            echo "Hyprland reloaded."
          fi
        fi
  '';
in
{
  environment.systemPackages = [
    rebuildScript
    restoreSshScript
    backupSshScript
    pkgs.nh
    pkgs.nvd
    pkgs.age
    pkgs.gnutar
  ];
}
