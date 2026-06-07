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

    # Fix openldap for bottles pkg
    (final: prev: {
      openldap = prev.openldap.overrideAttrs (old: {
        doCheck = false;
      });
    })

    # Fix for firefoxpwa
    (final: prev: {
      firefoxpwa-unwrapped = prev.firefoxpwa-unwrapped.overrideAttrs (old: {
        postInstall =
          (old.postInstall or "")
          + ''
        mkdir -p $out/lib/firefoxpwa
          '';
      });
    })

    # Fix for firefoxpwa (old)
    # (final: prev: {
    #   firefoxpwa = (import (builtins.fetchTarball {
    #     url = "https://github.com/NixOS/nixpkgs/archive/refs/pull/525720/head.tar.gz";
    #     sha256 = "sha256:106is7a2ajg6giz9rig7xzgp8ghywwnkmw07wc286g5x8qqc8xsq";
    #   }) { system = prev.system; }).firefoxpwa;
    # })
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
        rev = "2d915236dcb2147e95d068eba702f4d07efe9caf";
        sha256 = "sha256-e85y8ouhPbM3metBsIAciQi0MRWq1pGrQPkrYcp2Lgs=";
      };
    });
  };

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # --- PROGRAMS ---
  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.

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

  programs.git.enable = true;
  programs.git.lfs.enable = true;
  programs.firefox = {
    enable = true;
    package = pkgs.firefox;
    nativeMessagingHosts.packages = lib.mkAfter [ pkgs.firefoxpwa ];
  };
  programs.direnv.enable = true;
  programs.java.enable = true;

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
    virtualbox
    podman
    podman-compose
    pods
    lazydocker
    buildah
    fuse-overlayfs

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
    # vlc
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
    # newsflash    # modern feed reader

    # --- System Monitoring & Info ---
    # --------------------------------
    htop

    # --- Backups ---
    # ---------------
    borgbackup
    pika-backup # simple backups based on borg

    # --- Security ---
    # ----------------
    (pass.withExtensions (extensions: [
    extensions.pass-otp ]))

    # --- Communication ---
    # ---------------------
    telegram-desktop

    # --- Misc / Unsorted ---
    # -----------------------
    # none
    seahorse
    bibata-cursors
    dconf-editor
    file
    menulibre
    ffmpegthumbnailer

    # If use see this: https://github.com/NixOS/nixpkgs/issues/338367#issuecomment-3759333790
    # wineWow64Packages.waylandFull
    # winetricks
    bottles

    # --- TODOs ---
    # -------------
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
