{ lib, pkgs, inputs, ... }:

{
  nixpkgs.config = {
    allowUnfree = true;
    # JoyPixels has 2 licenses (free aafgreement and NixOS appendix)
    # and requires acceptance via var
    joypixels.acceptLicense = true;
  };

  nixpkgs.overlays = [
    # nixpkgs-unstable prefix
    (final: prev: {
      unstable = import inputs.nixpkgs-unstable {
        inherit (prev) system;
        config = prev.config // {
          allowUnfree = true;
        };
      };
    })

    # enable emacs-overlay
    inputs.emacs-overlay.overlays.default
  ];

  # --- SERVICES ---

  services.emacs = {
    enable = true;
    defaultEditor = true;
    # package = pkgs.emacs-git-pgtk;
    package = pkgs.emacs-git-pgtk.overrideAttrs (old: {
      src = pkgs.fetchFromGitHub {
        owner = "emacs-mirror";
        repo = "emacs";
        rev = "19a7d4ce7c6b075f2ff5d98f3e8c5c0e8e4a61cd";
        sha256 = "sha256-GBJjULYxy3AXJ7QNvzs/gz77OOLuoIjgtnC636yjEJY=";
      };
    });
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
    enableSSHSupport = true;
  };

  programs.zsh = {
    enable = true;
    # TODO: research
    # enableBashCompletion = true;
    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;
  };

  programs.nix-ld.enable = true;
  # programs.nix-ld.libraries = with pkgs; [
  #   gtk3
  # ];

  programs.git.enable = true;
  programs.git.lfs.enable = true;
  programs.firefox = {
    enable = true;
    package = pkgs.firefox;
    nativeMessagingHosts.packages = lib.mkAfter [ pkgs.firefoxpwa ];
  };
  programs.direnv.enable = true;
  programs.java.enable = true;

  # VirtualBox
  virtualisation.virtualbox.host.enable = true;
  virtualisation.virtualbox.host.enableExtensionPack = true;
  users.extraGroups.vboxusers.members = [ "judaew" ];

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  environment.systemPackages = with pkgs; [
    # --- Core System & Shell Utilities ---
    # -------------------------------------
    # Shell Utilities
    bash # for compatibility with scripts
    chezmoi
    nix-tree
    pwgen
    tree
    wl-clipboard
    usbutils
    file
    zenity

    # --- Editors ---
    # ---------------
    mg

    # --- File Management & Archives ---
    # ----------------------------------
    # Management & Navigation
    lf
    ncdu
    dua
    visidata
    lnav
    # junction # pops up automatically when you open a file or link in another app
    ffmpegthumbnailer

    # Search & Inspection
    fd
    ripgrep # or ripgrep-all
    bat
    fzf
    mcfly
    exiftool

    # Sync
    rsync
    rclone

    # Archives
    file-roller
    p7zip
    unrar
    unzip
    lrzip

    # File Systems Tools
    btrfs-progs
    ntfs3g
    exfatprogs
    dosfstools

    # --- Spell checking ---
    # ----------------------
    aspell
    hunspell
    emacsPackages.jinx
    # Dicts
    aspellDicts.en
    aspellDicts.uk
    aspellDicts.ru
    hunspellDicts.en-us
    hunspellDicts.uk-ua
    hunspellDicts.ru-ru

    # --- Development: Toolchains & Languages ---
    # -------------------------------------------
    # Rust
    rustup
    rust-analyzer
    jetbrains.rust-rover

    # Go
    go
    gopls
    delve
    golangci-lint

    # C/C++ & LLVM
    llvmPackages_22.clang
    llvmPackages_22.clang-tools
    llvmPackages_22.lld
    llvmPackages_22.bintools
    llvmPackages_22.libcxx
    llvmPackages_22.lldb
    lldb_22
    mold
    gnumake
    cmake
    ninja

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
    efm-langserver
    editorconfig-checker
    # luajitPackages.luacheck

    # Other tools
    pkg-config

    # --- Verscion Control (Git) ---
    # ------------------------------
    # git and git-lfs enabled by programs.git{,-lfs}
    lazygit
    tig
    hub
    delta
    sublime-merge

    # --- Virtuaization & Container ---
    # ---------------------------------
    podman
    podman-compose
    pods
    lazydocker
    buildah
    fuse-overlayfs
    bottles # wine bottles

    # --- Development Tools ---
    # -------------------------
    jq
    universal-ctags
    android-tools
    ghq
    dbeaver-bin

    # --- Network & Web Tools ---
    # ---------------------------
    bind
    charles
    firefoxpwa
    maestral
    maestral-gui
    fragments    # bittorrent client
    miniserve
    warp         # fast and secure file transfer (Magic Wormhole protocol)

    # --- Terminals ---
    # -----------------
    ghostty
    tmux
    tmuxp
    hellwal

    # --- Multimedia: Video/Audio/Graphics ---
    # ----------------------------------------
    # Video/Audio Players & Editors
    ffmpeg-full
    handbrake
    shotcut
    crosspipe
    yt-dlp
    spotify

    # Graphics
    darktable
    gimp
    eyedropper # color picker
    switcheroo # converting images between different formats
    curtail    # simple image compressor

    # --- Office & Productivity ---
    # -----------------------------
    freeoffice
    zotero
    poedit
    pandoc
    libqalculate
    dialect      # translation app
    gradia       # make screenshots ready for the world

    # --- System Monitoring & Info ---
    # --------------------------------
    htop
    dconf-editor

    # --- Desktop Environment ---
    # ---------------------------
    # Nix compatibility
    appimage-run
    steam-run

    # Theming & Menu
    bibata-cursors
    menulibre

    # --- Backups ---
    # ---------------
    borgbackup
    pika-backup # simple backups based on borg

    # --- Security ---
    # ----------------
    (pass.withExtensions (extensions: [
      extensions.pass-otp ]))
    seahorse

    # --- Communication ---
    # ---------------------
    telegram-desktop

    # --- Misc / Unsorted / Todo ---
    # ------------------------------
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
