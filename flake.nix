{
  description = "judaew's Nix configuration for NixOS";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:NixOS/nixpkgs/nixos-26.05";

    # home-manager = {
    #   url = "github:nix-community/home-manager";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

    emacs-overlay = {
      url = "github:nix-community/emacs-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # TODO: nixpak/nixpkak, numtide/llm-agents.nix
  };

  outputs = { self, nixpkgs, nixpkgs-stable, emacs-overlay, ... }:
  let
    system = "x86_64-linux";

    config = {
      allowUnfree = true;
    };

    unstablePkgs = import nixpkgs {
      inherit system config;
    };

    emacsPkgs = import nixpkgs {
      inherit system config;
      overlays = [ emacs-overlay.overlay ];
    };
  in {
    nixosConfigurations.moonstone = nixpkgs-stable.lib.nixosSystem {
      inherit system;

      specialArgs = {
        unstablePkgs = unstablePkgs;
        emacsPkgs = emacsPkgs;
      };

      modules = [
        ./configuration.nix
        ./packages.nix
      ];
    };
  };
}
