{
  description = "judaew's Nix configuration for NixOS";

  nixConfig = {
    extra-substituters = [
      "https://nix-community.cachix.org"
    ];
    extra-trusted-public-keys = [
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/release-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    # emacs-overlay = {
    #   url = "github:nix-community/emacs-overlay";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

    emacs-treesit-grammars = {
      url = "github:judaew/emacs-treesit-grammars";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    darwin = {
      url = "github:LnL7/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # TODO: nixpak/nixpkak, numtide/llm-agents.nix
  };

  outputs = inputs @ { self, nixpkgs, ... }:
  let
    hosts = {
      moonstone = {
        system = "x86_64-linux";
        type = "nixos";
      };
      olivine = {
        system = "x86_64-darwin";
        type = "darwin";
      };
    };

    mkHost = hostname: host:
    let
      unstable = import inputs.nixpkgs-unstable {
        inherit (host) system;
      };
    in
    if host.type == "nixos" then
      nixpkgs.lib.nixosSystem {
        inherit (host) system;
        specialArgs = {
          inherit inputs hostname unstable;
        };
        modules = [
          ./hosts/${hostname}/configuration.nix
        ];
      }
    else
      inputs.darwin.lib.darwinSystem {
        inherit (host) system;
        specialArgs = {
          inherit inputs hostname unstable;
        };
        modules = [
          ./hosts/${hostname}/configuration.nix
        ];
      };

    configs = nixpkgs.lib.mapAttrs (hostname: host: {
      type = host.type;
      value = mkHost hostname host;
    }) hosts;
  in {
    nixosConfigurations =
      nixpkgs.lib.mapAttrs (_: v: v.value)
        (nixpkgs.lib.filterAttrs (_: v: v.type == "nixos") configs);

    darwinConfigurations =
      nixpkgs.lib.mapAttrs (_: v: v.value)
        (nixpkgs.lib.filterAttrs (_: v: v.type == "darwin") configs);
  };
}
