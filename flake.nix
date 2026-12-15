{
  description = "florian's NixOS Setup";

  inputs = {
    # Stable release. To upgrade later (e.g. to 27.05), change both "26.11"s
    # below and run `nix flake update`.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { self, nixpkgs, home-manager, ... }@inputs:
    let
      # ---- Change these to match your machine ---------------------------
      username = "florian"; # your Linux login name (the one you made in the installer)
      hostname = "desktop"; # must match the name used in `nixos-rebuild --flake .#desktop`
      # ---------------------------------------------------------------------

      system = "x86_64-linux";
      specialArgs = { inherit inputs username hostname; };
    in
    {
      nixosConfigurations.${hostname} = nixpkgs.lib.nixosSystem {
        inherit system specialArgs;
        modules = [
          ./hosts/desktop/configuration.nix

          # Home Manager runs as part of `nixos-rebuild switch`
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "hm-backup"; # don't fail on pre-existing dotfiles
            home-manager.extraSpecialArgs = specialArgs;
            home-manager.users.${username} = import ./home;
          }
        ];
      };

      # `nix flake init -t ~/nixos#research` in a new project folder
      templates.research = {
        path = ./templates/research;
        description = "Research dev shell";
      };

      formatter.${system} = nixpkgs.legacyPackages.${system}.nixfmt;
    };
}
