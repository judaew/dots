{
  description = "judaew's Nix configuration for NixOS";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    # emacs-overlay = {
    #   url = "github:nix-community/emacs-overlay";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

    # TODO: nixpak/nixpkak, numtide/llm-agents.nix
  };

  outputs = inputs @ { self, nixpkgs, ... }:
  let
    hosts = {
      moonstone = "x86_64-linux";
      # olivine = "x86_64-darwin";
    };

  unstablePkgs = import inputs.nixpkgs-unstable {
      system = "x86_64-linux";
  };

  mkNixOS = hostname: system: nixpkgs.lib.nixosSystem {
    inherit system;
    specialArgs = {
      inherit inputs hostname;
      unstable = unstablePkgs;
    };
    modules = [
      ./hosts/${hostname}/configuration.nix
    ];
  };

  in {
    nixosConfigurations = nixpkgs.lib.mapAttrs mkNixOS hosts;
  };
}
