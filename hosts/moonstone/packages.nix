{ pkgs, unstable, inputs, ... }:

let
  emacsTreesit = inputs.emacs-treesit-grammars.lib;
  epkgs = unstable.emacsPackagesFor unstable.emacs-pgtk;

  # TODO: add _nolat dictionary
  # See https://github.com/brown-uk/dict_uk/issues/306
  hunspellDicts = pkgs.hunspellDicts // {
    uk_UA = pkgs.hunspellDicts.uk_UA.overrideAttrs (old: {
      postPatch = (old.postPatch or "") + ''
        sed -i '/^ICONV .* 0$/d' uk_UA.aff

        iconv_count=$(grep -c '^ICONV ' uk_UA.aff)
        sed -i "1s/^ICONV .*/ICONV $((iconv_count - 1))/" uk_UA.aff
      '';
    });
  };
in
{
  nixpkgs.config = {
    allowUnfree = true;
    # JoyPixels has 2 licenses (free aafgreement and NixOS appendix)
    # and requires acceptance via var
    joypixels.acceptLicense = true;
  };

  # nixpkgs.overlays = [
  #   # enable emacs-overlay
  #   inputs.emacs-overlay.overlays.default
  # ];

  # --- SERVICES ---

  services.earlyoom = {
    enable = true;
    freeMemThreshold = 5;
    freeSwapThreshold = 10;
  };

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
      (epkgs.callPackage ../../pkgs/applications/editors/emacs/elisp-packages/manual-packages/custom-css/package.nix {})
    ]);
  };

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # --- PROGRAMS ---
  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.

  programs.dconf.profiles.user.databases = [{
    settings = {
      "org/gnome/mutter" = {
        experimental-features = [
          "autoclose-xwayland" # automatically terminates Xwayland if all relevant X11 clients are gone
          "kms-modifiers" # allocate scanout buffers using "explicit modifiers" if your graphics driver supports it. Uncomment if you want to test NVIDIA optimizations
        ];
      };
    };
  }];

  programs.nautilus-open-any-terminal = {
    enable = true;
    terminal = "ghostty";
  };

  programs.gnupg.agent = {
    enable = true;
    # enableSSHSupport = true;
  };

  programs.zsh = {
    enable = true;
    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;
  };

  # programs.nix-ld.enable = true;
  # programs.nix-ld.libraries = with pkgs; [
  #   gtk3
  # ];

  programs.git = {
    enable = true;
    lfs.enable = true;
  };
  programs.firefox = {
    enable = true;
    package = unstable.firefox;
  };
  programs.direnv.enable = true;
  programs.java.enable = true;

  # Virtualization
  # Virt-manager (see https://wiki.nixos.org/wiki/Virt-manager)
  # virtualisation.libvirtd.enable = true;
  # programs.virt-manager.enable = true;
  # users.users.judaew.extraGroups = [ "libvirtd" ];
  #
  # MicroVM
  # See https://github.com/microvm-nix/microvm.nix

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  environment.systemPackages = with pkgs; [
    # --- Shell Utilities ---
    bash # for compatibility with scripts
    chezmoi
    pwgen
    tree
    wl-clipboard
    file

    # --- Editors ---
    zile

    # --- File Management & Archives ---
    # Management & Navigation
    yazi
    ncdu
    lnav

    # Search & Inspection
    fd
    ripgrep # or ripgrep-all
    bat
    fzf
    mcfly
    exiftool
    jq
    visidata

    # Archives
    file-roller
    _7zz
    unrar
    unzip

    # File Systems Tools
    ntfs3g
    exfatprogs
    dosfstools

    # --- Spell checking ---
    # (aspellWithDicts (dicts: with dicts; [en uk ru]))
    (hunspell.withDicts (dicts: with hunspellDicts; [en_US-large uk_UA ru_RU]))

    # --- Development: Toolchains & Languages ---
    # C/C++
    gcc
    gnumake

    # Rust
    # rustup
    # rust-analyzer

    # Go
    go
    gopls
    gotools
    delve
    golangci-lint

    # Python
    python314
    uv
    pyright

    # LSPs, linters for other languages
    nixd
    shellcheck
    bash-language-server
    lua-language-server
    dockerfile-language-server
    editorconfig-checker

    # Other tools
    pkg-config
    universal-ctags
    ghq
    dbeaver-bin

    # Nix tools
    nix-output-monitor

    # --- Verscion Control (Git) ---
    # git and git-lfs enabled by programs.git{,-lfs}
    tig
    gh
    sublime-merge

    # --- Virtuaization & Container ---
    quickemu
    quickgui
    podman
    podman-compose
    podman-tui
    # pods
    # buildah
    bottles # wine bottles

    # --- Network & Web Tools ---
    bind
    charles
    maestral
    maestral-gui
    transmission_4-gtk
    warp         # fast and secure file transfer (Magic Wormhole protocol)
    miniserve

    # --- Terminals ---
    ghostty
    tmux

    # --- Multimedia: Video/Audio/Graphics ---
    # Video/Audio Players & Editors
    ffmpeg
    yt-dlp
    spotify

    # Graphics
    darktable
    gimp
    unstable.photocraft
    unstable.lightcraft
    eyedropper # color picker

    # --- Office & Productivity ---
    unstable.wordcraft
    unstable.gridcraft
    zotero
    # poedit
    pandoc
    libqalculate

    # Thumbnailers for Nautiles
    ffmpegthumbnailer
    # Enable RAW (Camera) Image Thumbnails
    # See https://wiki.nixos.org/wiki/Thumbnails#Enable_RAW_(Camera)_Image_Thumbnails
    gdk-pixbuf
    # Allow gdk-pixbuf to thumbnail RAW photos by extracting the embedded jpeg
    (pkgs.writeTextFile {
      name = "raw-embedded-jpeg-thumbnailer";
      destination = "/share/thumbnailers/raw-embedded-jpeg.thumbnailer";
      text = ''
        [Thumbnailer Entry]
        TryExec=gdk-pixbuf-thumbnailer
        Exec=gdk-pixbuf-thumbnailer -s %s %u %o
        MimeType=image/x-canon-crw;image/x-canon-cr2;image/x-canon-cr3;image/x-adobe-dng;image/x-dng;image/x-nef;image/x-nikon-nef
      '';
    })

    # --- System Monitoring & Info ---
    # --------------------------------
    htop
    dconf-editor

    # --- Desktop Environment ---
    # Nix compatibility
    # appimage-run
    # steam-run

    # Theming & Menu
    bibata-cursors
    menulibre

    # --- Backups ---
    borgbackup
    pika-backup # simple backups based on borg

    # --- Security ---
    (pass.withExtensions (extensions: [
      extensions.pass-otp ]))
    seahorse
    pinentry-curses
    pinentry-emacs
    pinentry-gnome3

    # --- Communication ---
    telegram-desktop
    (pkgs.callPackage ../../pkgs/by-name/si/simplex-chat/package.nix {})

    # --- Unsorted / Todo ---
    # (pkgs.callPackage ../<path>/package.nix {})
    # rustdesk
    # kleopatra
    # jmeter
  ];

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
