{ pkgs, ... }:

{
  # --- GPU (NVIDIA) ---
  # --------------------
  hardware.nvidia = {
    open = true;
    branch = "latest";
    modesetting.enable = true;
    powerManagement.enable = true;
  };

  services.xserver.videoDrivers = [ "nvidia" ];
  environment.variables.LIBVA_DRIVER_NAME = "nvidia";

  # --- CPU (Intel) ---
  # -------------------
  hardware.cpu.intel.updateMicrocode = true;

  # --- Networking (Wi-Fi/Bluetooth) ---
  # ------------------------------------
  hardware.bluetooth.enable = true;

  hardware.bluetooth.settings = {
    General = {
      Name = "moonstone";
      FastConnectable = "true";
      Experimental = "true";
      JustWorkRepairing = "always";
    };
  };

  networking.networkmanager.enable = true;

  # Use modern nft backend instead of iptables
  networking.nftables.enable = true;

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Cloudflare WARP
  services.cloudflare-warp = {
    enable = true;
    package = pkgs.cloudflare-warp.override { headless = true; };
  };

  # --- Audio ---
  # -------------
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    jack.enable = true;
    pulse.enable = true;
  };

  # --- Other firmwares ---
  # -----------------------
  # Firmwares with a license allowing redistribution
  hardware.enableRedistributableFirmware = true;

  # Enable CUPS to print documents.
  # services.printing.enable = true;

  # Enable touch-pad support (enabled default in most desktopManager).
  # services.libinput.enable = true;

  # --- Boot Loader ---
  # -------------------
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.initrd.luks.devices = {
    crypted = {
      device = "/dev/disk/by-uuid/2203d7eb-d33a-47b4-bb2b-8dc323445ee0";
      preLVM = true;
      allowDiscards = true;
    };
  };

  # --- Kernel ---
  # --------------
  # boot.kernelPackages = pkgs.linuxPackages_latest;

  # --- File-system options ---
  fileSystems."/" = {
    options = [
      "noatime"
    ];
  };

  services.fstrim = {
    enable = true;
    interval = "weekly";
  };

  # --- Virtualization ---
  # ----------------------
  # Virtualbox Guest
  # virtualisation.virtualbox.guest.enable = true;

}
