{
  lib,
  config,
  pkgs,
  ...
}:
let
  cfg = config.gui.de.gnome;
in
{
  options.gui.de.gnome = lib.mkOption {
    description = "GNOME desktop with GDM, in client mode or autologin server mode.";
    default = { };
    type = lib.types.submodule {
      options = {
        enable = lib.mkEnableOption "GNOME Desktop Environment";

        mode = lib.mkOption {
          type = lib.types.enum [
            "client"
            "server"
          ];
          default = "client";
          description = "what mode to use, e.g.: client or server";
        };
      };
    };
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      {
        services = {
          desktopManager.gnome.enable = true;

          displayManager = {
            gdm = {
              enable = true;
            };
          }
          // lib.optionalAttrs (cfg.mode == "server") {
            autoLogin = {
              enable = true;
              user = "connor";
            };
          };
        };

        environment = {
          systemPackages =
            let
              gnomePkgs = with pkgs; [
                gnome-tweaks
                dconf2nix
                papirus-icon-theme
                adwaita-icon-theme
              ];
              gnomeExts =
                with pkgs.gnomeExtensions;
                lib.flatten [
                  tiling-shell
                  dash-to-panel
                  appindicator
                  vitals
                ];
            in
            gnomePkgs ++ gnomeExts;

          gnome.excludePackages =
            with pkgs;
            lib.flatten [
              gnome-contacts
              gnome-text-editor
              gnome-tour
              gnome-maps
              gnome-weather
              gnome-clocks
              gnome-characters
              gnome-user-docs
              geary
              epiphany
              gedit
              evince
              yelp
              gnome-console
              xterm

              (lib.optional (config.networking.hostName != "artemis") gnome-bluetooth)
            ];
        };
      }
    ]
  );
}
