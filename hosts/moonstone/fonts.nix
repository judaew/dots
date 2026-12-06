{ pkgs, ... }:

{
  fonts.packages = with pkgs; [
    dejavu_fonts
    fira
    jetbrains-mono
    joypixels
    roboto
    victor-mono
    iosevka
    noto-fonts-lgc-plus

    # Microsoft fonts
    corefonts
    vista-fonts
  ];
}
