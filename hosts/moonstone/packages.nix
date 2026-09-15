{ lib, pkgs, unstable, ... }:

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

  services.emacs = {
    enable = true;
    defaultEditor = true;
    package = (unstable.emacsPackagesFor unstable.emacs31-pgtk).emacsWithPackages (epkgs: [
      (epkgs.treesit-grammars.with-grammars (grammars: with grammars; [
        tree-sitter-bash
        tree-sitter-c
        tree-sitter-c-sharp
        tree-sitter-cmake
        tree-sitter-cpp
        tree-sitter-css
        tree-sitter-dockerfile
        tree-sitter-elixir
        tree-sitter-go
        tree-sitter-gomod
        tree-sitter-gowork
        tree-sitter-heex
        tree-sitter-html
        tree-sitter-java
        tree-sitter-javascript
        tree-sitter-jsdoc
        tree-sitter-json
        tree-sitter-lua
        tree-sitter-markdown
        tree-sitter-markdown-inline
        tree-sitter-nix
        tree-sitter-php
        tree-sitter-python
        tree-sitter-ruby
        tree-sitter-rust
        tree-sitter-toml
        tree-sitter-tsx
        tree-sitter-typescript
        tree-sitter-yaml
      ]))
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

  programs.nix-ld.enable = true;
  # programs.nix-ld.libraries = with pkgs; [
  #   gtk3
  # ];

  programs.git = {
    enable = true;
    lfs.enable = true;
  };
  programs.firefox = {
    enable = true;
    nativeMessagingHosts.packages = lib.mkAfter [ pkgs.firefoxpwa ];
  };
  programs.chromium = {
    enable = true;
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
    gphoto2

    # --- Editors ---
    mg

    # --- File Management & Archives ---
    # Management & Navigation
    lf
    ncdu
    # visidata
    lnav

    # Search & Inspection
    fd
    ripgrep # or ripgrep-all
    bat
    fzf
    mcfly
    exiftool
    jq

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
    (aspellWithDicts (dicts: with dicts; [en uk ru]))
    (hunspell.withDicts (dicts: with hunspellDicts; [en-us uk-ua ru-ru]))

    # --- Development: Toolchains & Languages ---
    # Build tools
    ninja

    # C/C++
    gcc
    gnumake

    # Rust
    rustup
    rust-analyzer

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

    # --- Verscion Control (Git) ---
    # git and git-lfs enabled by programs.git{,-lfs}
    lazygit
    tig
    hub
    delta
    sublime-merge

    # --- Virtuaization & Container ---
    podman
    podman-compose
    podman-tui
    # pods
    # buildah
    bottles # wine bottles

    # --- Network & Web Tools ---
    # chromium
    (google-chrome.override {
      commandLineArgs = [
        "--enable-features=AcceleratedVideoDecodeLinuxGL,VaapiOnNvidiaGPUs"
        "--ignore-gpu-blocklist"
        "--use-gl=angle"
        "--use-angle=gl"
        "--enable-zero-copy"
      ];
    })
    bind
    charles
    maestral
    maestral-gui
    fragments    # bittorrent client
    warp         # fast and secure file transfer (Magic Wormhole protocol)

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
    eyedropper # color picker

    # --- Office & Productivity ---
    # freeoffice
    # libreoffice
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
    appimage-run
    steam-run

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

    # --- Communication ---
    telegram-desktop

    # --- Unsorted / Todo ---
    # (pkgs.callPackage ../<path>/package.nix {})
    # kanata
    # rustdesk
    # kleopatra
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
