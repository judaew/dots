{ lib, pkgs, unstable, inputs, ... }:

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
      epkgs.vterm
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
    nix-tree
    pwgen
    tree
    wl-clipboard
    file
    zenity
    gphoto2

    # --- Editors ---
    mg

    # --- File Management & Archives ---
    # Management & Navigation
    lf
    ncdu
    dua
    visidata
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
    p7zip
    unrar
    unzip
    lrzip

    # File Systems Tools
    ntfs3g
    exfatprogs
    dosfstools

    # --- Spell checking ---
    aspell
    hunspell
    # Dicts
    aspellDicts.en
    aspellDicts.uk
    aspellDicts.ru
    hunspellDicts.en-us
    hunspellDicts.uk-ua
    hunspellDicts.ru-ru

    # --- Development: Toolchains & Languages ---
    # Build tools
    ninja

    # Rust
    rustup
    rust-analyzer
    jetbrains.rust-rover

    # Go
    go
    gopls
    delve
    golangci-lint

    # Python
    python315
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
    pods
    lazydocker
    buildah
    fuse-overlayfs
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
    firefoxpwa
    maestral
    maestral-gui
    fragments    # bittorrent client
    warp         # fast and secure file transfer (Magic Wormhole protocol)

    # --- Terminals ---
    ghostty
    tmux
    tmuxp
    hellwal

    # --- Multimedia: Video/Audio/Graphics ---
    # Video/Audio Players & Editors
    ffmpeg
    handbrake
    shotcut
    crosspipe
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
    gradia       # make screenshots ready for the world

    # Thumbnailers for Nautiles
    ffmpegthumbnailer
    nufraw
    nufraw-thumbnailer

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
    simplex-chat-desktop

    # --- Unsorted / Todo ---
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
