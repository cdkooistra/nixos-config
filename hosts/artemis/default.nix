#
# Artemis, goddess of the hunt, thin and mobile workstation for productivity and development.
#

{
  mkHost,
  network,
  secrets,
  ...
}:

mkHost {
  name = "artemis";
  arch = "x86_64-linux";
  channel = "unstable";

  system =
    { pkgs, ... }:
    {
      age = {
        identityPaths = [
          "/home/connor/.ssh/id_ed25519"
        ];
        secrets.passwd.file = "${secrets}/passwd.age";
      };

      graphics = {
        amd.enable = true;
        displaylink.enable = true;
        wayland = {
          enable = true;
          xwayland.enable = true;
        };
      };

      gui.de.dux.enable = true;

      software = {
        docker.enable = true;
        espanso.enable = true;
        tailscale = {
          enable = true;
          systray = true;
        };
        syncthing = {
          enable = true;
          deviceId = network.devices.artemis;
          peers.sisyphus = network.devices.sisyphus;
        };
      };

      system = {
        dev.enable = true;
        appformats = {
          appimage.enable = true;

          flatpak = {
            enable = true;
            updateSchedule = "daily";
          };
        };
        xdg.enable = true;
      };

      # saleae logic analyzer (udev rules + app)
      hardware.saleae-logic.enable = true;
      environment.systemPackages = [ pkgs.saleae-logic-2 ];

      # keychron support
      services.udev.extraRules = ''
        KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="3434", ATTRS{idProduct}=="1610", MODE="0660", TAG+="uaccess", TAG+="udev-acl"
      '';

      boot.loader = {
        systemd-boot = {
          enable = true;
          configurationLimit = 4;
        };
        efi.canTouchEfiVariables = true;
        timeout = 4;
      };

      swapDevices = [
        {
          device = "/swapfile";
          size = 8 * 1024;
          options = [ "discard" ];
        }
      ];

      system.stateVersion = "25.05";
    };

  user = {
    apps = {
      discord.enable = true;
      obsidian.enable = true;
      onlyoffice.enable = true;
      proton.enable = true;
      rustconn.enable = true;
      signal.enable = true;
      spotify.enable = true;
      zen.enable = true;
    };
  };
}
