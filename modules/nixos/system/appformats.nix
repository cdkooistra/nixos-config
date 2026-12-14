{
  lib,
  config,
  pkgs,
  ...
}:

let
  cfg = config.system.appformats;
in
{
  options.system.appformats = lib.mkOption {
    description = "Support for non-Nix app formats: AppImage and Flatpak.";
    default = { };
    type = lib.types.submodule {
      options = {
        appimage = lib.mkOption {
          description = "AppImage support through appimage-run, registered with binfmt.";
          default = { };
          type = lib.types.submodule {
            options = {
              enable = lib.mkEnableOption "AppImage";
              extraPkgs = lib.mkOption {
                type = lib.types.listOf lib.types.package;
                default = [ ];
                description = "packages to make available to AppImages at runtime.";
              };
            };
          };
        };
        flatpak = lib.mkOption {
          description = "Flatpak support. The apps themselves are installed per user by home-manager.";
          default = { };
          type = lib.types.submodule {
            options = {
              enable = lib.mkEnableOption "Flatpak";
              updateSchedule = lib.mkOption {
                type = lib.types.str;
                default = "weekly";
                description = "what update schedule to use for flatpak apps.";
              };
            };
          };
        };
      };
    };
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.appimage.enable {
      programs.appimage = {
        enable = true;
        binfmt = true;
        package = pkgs.appimage-run.override {
          extraPkgs = pkgs: cfg.appimage.extraPkgs;
        };
      };
    })
    (lib.mkIf cfg.flatpak.enable {
      services.flatpak.enable = true;
    })
  ];
}
