{
  description = "judaew's Nix configuration for NixOS";

  # nixConfig = {
  #   extra-substituters = [
  #     "https://nix-community.cachix.org"
  #   ];
  #   extra-trusted-public-keys = [
  #     "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
  #   ];
  # };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    # emacs-overlay = {
    #   url = "github:nix-community/emacs-overlay";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

    emacs-treesit-grammars = {
      url = "github:judaew/emacs-treesit-grammars";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    # TODO: nixpak/nixpkak, numtide/llm-agents.nix
  };

  outputs =
    inputs@{ self, nixpkgs, ... }:
    let
      # nixpkgs package config — single source of truth,
      # applied to system pkgs, unstable, and overlays.
      nixpkgsConfig = {
        allowUnfree = true;
        joypixels.acceptLicense = true;
      };

      nixpkgsOverlays = [
      ];

      hosts = {
        moonstone.system = "x86_64-linux";
      };

      mkPkgs =
        source: system:
        import source {
          inherit system;
          config = nixpkgsConfig;
          overlays = nixpkgsOverlays;
        };

      mkHost =
        hostname: host:
        nixpkgs.lib.nixosSystem {
          inherit (host) system;
          specialArgs = {
            inherit inputs hostname;
            unstable = mkPkgs inputs.nixpkgs-unstable host.system;
          };
          modules = [
            ./hosts/${hostname}/configuration.nix
            ({ ... }: {
              nixpkgs.config = nixpkgsConfig;
              nixpkgs.overlays = nixpkgsOverlays;
            })
          ];
        };
    in
    {
      nixosConfigurations = nixpkgs.lib.mapAttrs mkHost hosts;
      formatter.x86_64-linux = nixpkgs.legacyPackages.x86_64-linux.nixfmt-tree;
    };
}
