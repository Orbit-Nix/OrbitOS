{
  description = "OrbitOS. A modular, multi-host NixOS configuration template.";

  # ==========================================================================
  #  INPUTS
  #  Everything OrbitOS builds on. `nix flake update` moves all of these to
  #  their latest revisions, and .github/workflows/flake-update.yml runs that
  #  for you every Sunday.
  # ==========================================================================
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    # Home Manager. Owns everything under users/<name>/home.nix.
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Orbit CLI. Provides `orbit` and `orbit shell <name>` to switch desktops.
    orbit-cli = {
      url = "github:Orbit-Nix/orbit-cli";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Flatpak as a Nix module, so Flatpak apps are declarative. This flake has
    # no inputs of its own, so there is nothing here to make it follow ours.
    nix-flatpak.url = "github:gmodena/nix-flatpak";

    # DriftWM. Monitor and workspace layout tool, used by the Hyprland setup.
    driftwm = {
      url = "github:malbiruk/driftwm";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Declarative partitioning for servers and the portable USB install.
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # --- Desktop shells. All three are optional, pick one per host. ---

    # illogical-impulse: the base dotfiles, and the end4-pC / ii-vynx shells.
    illogical-flake = {
      url = "github:soymou/illogical-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    end4-pC = {
      url = "github:pctrade/end4-pC";
      flake = false;
    };
    ii-vynx = {
      url = "github:vaguesyntax/ii-vynx";
      flake = false;
    };

    # Midnight Shell, a Caelestia fork.
    midnight-shell = {
      url = "github:dim-ghub/midnight-shell";
    };

    # DankMaterialShell and its plugin registry.
    dms = {
      url = "github:AvengeMedia/DankMaterialShell/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dms-plugin-registry = {
      url = "github:AvengeMedia/dms-plugin-registry";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Noctalia Shell.
    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # --- Extra software that is not in nixpkgs. ---
    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  # ==========================================================================
  #  OUTPUTS
  #  One entry in nixosConfigurations per machine. The list of example hosts
  #  below is a starting point, not a requirement: delete the ones you do not
  #  own, rename the rest, and add your own (see docs/MODULES.md).
  # ==========================================================================
  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      driftwm,
      nix-flatpak,
      disko,
      ...
    }@inputs:
    let
      system = "x86_64-linux";

      # Your primary account. Must match a directory name under users/.
      # Rename users/user to your own name, or leave it and change this line.
      username = "user";

      pkgs = nixpkgs.legacyPackages.${system};

      # Handed to every module that declares `username` or `inputs`, so the
      # username is written down once instead of in every module.
      specialArgs = { inherit inputs username; };

      # Home Manager wiring shared by every graphical host.
      homeManagerModule = {
        home-manager.useGlobalPkgs = true;
        home-manager.useUserPackages = true;
        home-manager.backupFileExtension = "backup";
        home-manager.extraSpecialArgs = specialArgs;
        home-manager.users.${username} = import (./users + "/${username}/home.nix");
      };

      # Modules every machine with a desktop gets.
      guiModules = [
        nix-flatpak.nixosModules.nix-flatpak
        driftwm.nixosModules.default
        home-manager.nixosModules.home-manager
        homeManagerModule
      ];

      # Modules every headless machine gets.
      serverModules = [
        disko.nixosModules.disko
      ];

      # A host is the shared modules plus one file under hosts/ that lists what
      # that specific machine imports. Everything else about a machine lives in
      # that file, so adding a host never means touching this one.
      mkHost =
        sharedModules: path:
        nixpkgs.lib.nixosSystem {
          inherit system specialArgs;
          modules = sharedModules ++ [ path ];
        };
    in
    {
      nixosConfigurations = {
        # Laptop: hybrid Intel + NVIDIA, keyboard, screen, battery.
        laptop = mkHost guiModules ./hosts/laptop;

        # Desktop: single NVIDIA GPU, and the machine you stream from.
        desktop = mkHost guiModules ./hosts/desktop;

        # Portable: no specific hardware, meant to live on a USB stick.
        portable = mkHost (guiModules ++ serverModules) ./hosts/portable;

        # Server: headless, no desktop, runs the Docker stacks.
        server = mkHost serverModules ./hosts/server;
      };

      # `nix fmt` runs this over the tree. It is nixfmt rather than nixpkgs-fmt
      # because nixpkgs-fmt no longer evaluates on current nixpkgs-unstable, which
      # breaks `nix flake check` on the formatter output. nixfmt-tree is the
      # wrapper that walks the tree and hands the files to it.
      formatter.${system} = pkgs.nixfmt-tree;
    };
}
