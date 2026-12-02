{
  description = "NixOS configuration for a laptop";

  inputs = {
    # the latest nixpkgs stable branch
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-26.11";

    # the official NixOS package source, here the nixos-unstable branch
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    # disko module
    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # home-manager
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # zen-browser
    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      nixpkgs-stable,
      disko,
      zen-browser,
      home-manager,
      ...
    }:
    let
      system = "x86_64-linux";

      # The single source of truth for the user name and home directory; every
      # module reads them from specialArgs instead of hardcoding them.
      username = "rum";
      homeDirectory = "/home/${username}";

      # Path of the deployment clone: /etc/nixos is a git clone of this
      # repository and the system is built from it.
      # Workflow: edit here -> commit & push -> run `just sync` in /etc/nixos
      #   -> `just build`
      # This repository is the only editing source; /etc/nixos must not be
      # edited directly (that would make `git pull` conflict).
      deploymentPath = "/etc/nixos";

      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };

      # used to pin a package to the stable branch
      pkgs-stable = import nixpkgs-stable {
        inherit system;
        config.allowUnfree = true;
      };

      # The Home Manager embedded in NixOS and the standalone Home Manager
      # share the same module list and specialArgs. They used to be written
      # out twice, and the standalone one forgot to pass pkgs-stable, which
      # made it impossible to build.
      homeManagerModules = [
        ./home/home.nix
        zen-browser.homeModules.twilight
      ];
      homeManagerExtraSpecialArgs = {
        inherit username homeDirectory deploymentPath;
        inherit pkgs-stable;
      };
    in
    {
      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        inherit pkgs;
        specialArgs = {
          inherit inputs username homeDirectory deploymentPath;
          inherit pkgs-stable;
        };
        modules = [
          ./configuration.nix

          # Import disko module
          disko.nixosModules.disko
          ./disko/disko.nix

          home-manager.nixosModules.home-manager {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "bak";
            home-manager.overwriteBackup = true;
            home-manager.users.${username} = {
              imports = homeManagerModules;
            };
            home-manager.extraSpecialArgs = homeManagerExtraSpecialArgs;
          }
        ];
      };

      # standalone Home Manager configuration, used for home-manager option
      # completion in nixd
      homeConfigurations.${username} = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = homeManagerModules;
        extraSpecialArgs = homeManagerExtraSpecialArgs;
      };
    };
}
