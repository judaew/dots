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

  # --- Networking (Wi-Fi/Bluetooth) ---
  # ------------------------------------
  hardware.bluetooth.enable = true;

  hardware.bluetooth.settings = {
    General = {
      Name = "moonstone";
      FastConnectable = "true";
      Experimental = "true";
      JustWorksRepairing = "always";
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

  # --- Other firmwares ---
  # -----------------------
  # Firmwares with a license allowing redistribution
  hardware.enableRedistributableFirmware = true;

  # --- Boot Loader ---
  # -------------------
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  boot.initrd.luks.devices = {
    crypted = {
      device = "/dev/disk/by-uuid/2203d7eb-d33a-47b4-bb2b-8dc323445ee0";
      allowDiscards = true;
      crypttabExtraOpts = [ "fido2-device=auto" ];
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
}
