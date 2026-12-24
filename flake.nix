{
  inputs = {
    nixpkgs-unpatched.url = "https://channels.nixos.org/nixos-unstable-small/nixexprs.tar.zst";

    nixos-hardware-unpatched.url = "github:NixOS/nixos-hardware";
    nixos-hardware-unpatched.inputs.nixpkgs.follows = "nixpkgs-unpatched";

    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs-unpatched";

    darwin.url = "github:nix-darwin/nix-darwin";
    darwin.inputs.nixpkgs.follows = "nixpkgs-unpatched";

    nix-index-database.url = "github:nix-community/nix-index-database";
    nix-index-database.inputs.nixpkgs.follows = "nixpkgs-unpatched";

    t2fanrd.url = "github:GnomedDev/t2fanrd/feat/min-max-override";
    t2fanrd.inputs.nixpkgs.follows = "nixpkgs-unpatched";

    tts-service.url = "github:Discord-TTS/tts-service";
    tts-service.inputs.nixpkgs.follows = "nixpkgs-unpatched";
    tts-service.inputs.flake-utils.follows = "flake-utils";

    flake-utils.url = "github:numtide/flake-utils";

    aac-board.url = "git+ssh://git@github.com/saltyfoxes/aac-board";
    aac-board.inputs.nixpkgs.follows = "nixpkgs-unpatched";
    aac-board.inputs.flake-utils.follows = "flake-utils";

    # Raw inputs
    machSrc = {
      type = "github";
      owner = "cloudflare";
      repo = "networkquality-rs";
      flake = false;
    };
    predbatSrc = {
      type = "github";
      owner = "springfall2008";
      repo = "batpred";
      flake = false;
    };
    foxessModbusSrc = {
      type = "github";
      owner = "nathanmarlor";
      repo = "foxess_modbus";
      flake = false;
    };
    jninja2TemplateSrc = {
      type = "github";
      owner = "PiotrMachowski";
      repo = "Home-Assistant-Lovelace-HTML-Jinja2-Template-card";
      flake = false;
    };
    powerFlowCardSrc = {
      type = "github";
      owner = "flixlix";
      repo = "power-flow-card-plus";
      flake = false;
    };
    myEnergiSrc = {
      type = "github";
      owner = "CJNE";
      repo = "ha-myenergi";
      flake = false;
    };
  };

  outputs =
    {
      nixpkgs-unpatched,
      nixos-hardware-unpatched,
      darwin,
      home-manager,
      t2fanrd,
      ...
    }@specialArgs:
    let
      # No-op for now, do not currently need to apply any patches.
      lib = nixpkgs-unpatched.lib;
      nixpkgs = lib.genAttrs [ "x86_64-linux" "aarch64-linux" "aarch64-darwin" ] (
        system: nixpkgs-unpatched
      );

      pkgs = lib.mapAttrs (
        system: nixpkgs:
        import nixpkgs {
          inherit system;
          overlays = import ./common/overlays/system-nix.nix { inherit lib system; };
          config = {
            allowUnfree = true;
            android_sdk.accept_license = true;
          };
        }
      ) nixpkgs;

      # No-op for now, do not currently need to apply any patches.
      nixos-hardware = lib.mapAttrs (system: pkgs: nixos-hardware-unpatched) pkgs;
    in
    {
      inherit pkgs;

      formatter = lib.mapAttrs (_: pkgs: pkgs.nixfmt-tree) pkgs;
      packages = lib.mapAttrs (system: pkgs: {
        predbat = pkgs.callPackage ./machines/living-nuc/packages/predbat.nix specialArgs;
      }) pkgs;

      darwinConfigurations.gnome = darwin.lib.darwinSystem {
        pkgs = pkgs.aarch64-darwin;
        specialArgs = specialArgs // {
          nixpkgs = nixpkgs.aarch64-darwin;
        };
        modules = [
          home-manager.darwinModules.home-manager
          ./configuration.darwin.nix

          ./common/modules/home-manager.nix

          ./common/users/gnome/general
          ./common/users/gnome/general/darwin.nix
          ./common/users/gnome/graphical.nix
        ];
      };

      nixosConfigurations = {
        living-mac = lib.nixosSystem {
          pkgs = pkgs.x86_64-linux;
          specialArgs = specialArgs // {
            nixpkgs = nixpkgs.x86_64-linux;
            sharePath = "/srv/share";
          };
          modules = [
            ./configuration.nix

            ./common/modules/samba.nix
            ./common/modules/swapfile.nix
            ./common/modules/qbittorrent.nix
            ./common/modules/home-manager.nix
            ./common/modules/systemd-boot.nix
            ./common/modules/disable-sleep.nix
            ./common/modules/tailscale-server.nix

            ./common/users/gnome/general
            ./common/users/gnome/general/linux.nix

            ./common/users/fox/general.nix
            ./common/users/jax/general.nix

            ./machines/living-mac/modules/acme.nix
            ./machines/living-mac/modules/unifi.nix
            ./machines/living-mac/modules/iperf3.nix
            ./machines/living-mac/modules/restic.nix
            ./machines/living-mac/modules/immich.nix
            ./machines/living-mac/modules/t2fanrd.nix
            ./machines/living-mac/modules/firmware.nix
            ./machines/living-mac/modules/nextcloud.nix
            ./machines/living-mac/modules/aac-board.nix
            ./machines/living-mac/modules/vaultwarden.nix
            ./machines/living-mac/modules/hardware-configuration.nix

            (import "${nixos-hardware.x86_64-linux}/apple/t2")
            home-manager.nixosModules.home-manager
            t2fanrd.nixosModules.t2fanrd
          ];
        };

        living-nuc = lib.nixosSystem {
          pkgs = pkgs.x86_64-linux;
          specialArgs = specialArgs // {
            nixpkgs = nixpkgs.x86_64-linux;
            sharePath = "/mnt/ext-hdd";
          };
          modules = [
            ./configuration.nix

            ./common/modules/samba.nix
            ./common/modules/swapfile.nix
            ./common/modules/qbittorrent.nix
            ./common/modules/home-manager.nix
            ./common/modules/systemd-boot.nix
            ./common/modules/disable-sleep.nix
            ./common/modules/tailscale-server.nix

            ./common/users/gnome/general
            ./common/users/gnome/general/linux.nix

            ./common/users/sleepy/general.nix

            ./machines/living-nuc/modules/kodi.nix
            ./machines/living-nuc/modules/restic.nix
            ./machines/living-nuc/modules/firmware.nix
            ./machines/living-nuc/modules/minecraft.nix
            ./machines/living-nuc/modules/home-assistant.nix
            ./machines/living-nuc/modules/hardware-configuration.nix

            home-manager.nixosModules.home-manager
            t2fanrd.nixosModules.t2fanrd
          ];
        };

        tts-service-5 = lib.nixosSystem {
          pkgs = pkgs.x86_64-linux;
          specialArgs = specialArgs // {
            nixpkgs = nixpkgs.x86_64-linux;
            ipBlock = "2a0a:4cc0:c1:9546::";
            tailscaleHostname = "tts-service-5";
          };
          modules = [
            ./configuration.nix

            ./common/modules/tts-service.nix
            ./common/modules/home-manager.nix
            ./common/modules/disable-sleep.nix
            ./common/modules/tailscale-server.nix

            ./common/users/gnome/general
            ./common/users/gnome/general/linux.nix

            ./machines/tts-service/modules
            ./machines/tts-service/modules/environment.nix
            ./machines/tts-service/modules/hw-config-x64.nix

            home-manager.nixosModules.home-manager
          ];
        };

        vm-aarch64-linux = lib.nixosSystem {
          pkgs = pkgs.aarch64-linux;
          specialArgs = specialArgs // {
            nixpkgs = nixpkgs.aarch64-linux;
          };
          modules = [
            ./configuration.nix

            ./common/modules/orbstack.nix

            ./common/users/gnome/general
            ./common/users/gnome/general/linux.nix

            home-manager.nixosModules.home-manager
          ];
        };
      };
    };
}
