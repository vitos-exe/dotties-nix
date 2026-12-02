{
  description = "nix-darwin + home-manager setup (migrated from the mise-based dotties)";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Installs and pins Homebrew itself (needed for GUI casks) and the taps.
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";

    # Third-party cask taps (non-flake inputs, so they are pinned in flake.lock).
    homebrew-aerospace = {
      url = "github:nikitabobko/homebrew-tap";
      flake = false;
    };
    homebrew-search = {
      url = "github:driceroland/homebrew-tap";
      flake = false;
    };
  };

  outputs = inputs@{ self, nixpkgs, nix-darwin, home-manager, nix-homebrew, ... }:
    let
      mkDarwin = { user, system ? "aarch64-darwin" }:
        nix-darwin.lib.darwinSystem {
          inherit system;
          specialArgs = {
            inherit inputs user;
            # Where this repo is checked out. Files that tools write to at runtime
            # (nvim, fish) are symlinked live into this checkout, not into the store.
            repoPath = "/Users/${user}/.config/dotties-nix";
          };
          modules = [
            ./darwin
            nix-homebrew.darwinModules.nix-homebrew
            home-manager.darwinModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                backupFileExtension = "pre-nix";
                extraSpecialArgs = {
                  inherit inputs user;
                  repoPath = "/Users/${user}/.config/dotties-nix";
                };
                users.${user} = import ./home;
              };
            }
          ];
        };
    in
    {
      darwinConfigurations = {
        # The real Mac.
        macbook = mkDarwin { user = "vitalii.chernysh"; };
        # The headless tart VM used to test this repo from scratch.
        tart = mkDarwin { user = "admin"; };
      };
    };
}
