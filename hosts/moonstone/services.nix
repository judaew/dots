{ pkgs, ... }:

{
  # Display Manager and Desktop Environment
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  services.gnome = {
    core-developer-tools.enable = false;
    games.enable = false;
  };

  services.earlyoom = {
    enable = true;
    freeMemThreshold = 5;
    freeSwapThreshold = 10;
  };

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # raop (airplay) discovery support for pipewire
  services = {
    avahi.enable = true;
    pipewire = {
      package = pkgs.pipewire.override {
        raopSupport = true;
      };
      raopOpenFirewall = true;
      extraConfig.pipewire = {
        "99-raop-discovery" = {
          "context.modules" = [
            {
              name = "libpipewire-module-zeroconf-discover";
              args = {};
            }
            {
              name = "libpipewire-module-raop-discover";
              args = {
                "stream.rules" = [
                  {
                    matches = [
                      { "raop.ip" = "~^[0-9]+\\.[0-9]+\\.[0-9]+\\.[0-9]+$"; }
                    ];
                    actions = {
                      "create-stream" = {};
                    };
                  }
                ];
              };
            }
          ];
        };
      };
    };
  };
}
