{ unstable, inputs, ... }:

let
  emacsTreesit = inputs.emacs-treesit-grammars.lib;
  epkgs = unstable.emacsPackagesFor unstable.emacs-pgtk;
in

{
  services.emacs = {
    enable = true;
    defaultEditor = true;
    package = epkgs.emacsWithPackages (e: [
      (emacsTreesit.withGrammars {
        pkgs = unstable;
        epkgs = e;
        languages = emacsTreesit.languages ++ [ "tree-sitter-nix" ];
      })
      epkgs.jinx
      epkgs.ghostel
      epkgs.custom-css
    ]);
  };
}
