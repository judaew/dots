# This file is for testing with `nix-build`
#
{ pkgs ? import <nixpkgs> {} }:

let
  emacsPackages = pkgs.emacsPackagesFor pkgs.emacs;
in
  emacsPackages.callPackage ./package.nix {}
