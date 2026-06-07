{
  description = "judaew's Nix configuration for NixOS";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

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

  outputs = inputs @ { self, nixpkgs, ... }:
  let
    hosts = {
      moonstone = "x86_64-linux";
      olivine = "x86_64-darwin";
    };

  mkNixOS = hostname: system: nixpkgs.lib.nixosSystem {
    inherit system;
    specialArgs = { inherit inputs; inherit hostname; };
    modules = [ ./hosts/${hostname}/configuration.nix ];
  };
  in {
    nixosConfigurations = nixpkgs.lib.mapAttrs mkNixOS hosts;

  # in {
  #   nixosConfigurations.moonstone = nixpkgs.lib.nixosSystem {
  #     inherit system;
  #     specialArgs = { inherit inputs; };

  #     modules = [
  #       ./configuration.nix
  #       ./packages.nix
  #     ];
  #   };
  };
}
