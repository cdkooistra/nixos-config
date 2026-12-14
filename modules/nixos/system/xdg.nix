{
  config,
  lib,
  ...
}:

let
  cfg = config.system.xdg;
in
{
  options.system.xdg = lib.mkOption {
    description = "XDG integration: portals, MIME defaults, icons, menus, autostart and user directories.";
    default = { };
    type = lib.types.submodule {
      options = {
        enable = lib.mkEnableOption "XDG integration between apps and the system";

        userDirs = lib.mkOption {
          description = "XDG user directories, managed by home-manager.";
          default = { };
          type = lib.types.submodule {
            options = {
              enable = lib.mkOption {
                description = "whether home-manager manages the XDG user directories (Documents, Downloads, ...).";
                type = lib.types.bool;
                default = true;
              };
              # consumed by Home Manager
              extra = lib.mkOption {
                description = "extra XDG user directories, name -> path; consumed by home-manager.";
                type = lib.types.attrsOf lib.types.str;
                default = { };
              };
            };
          };
        };

        defaultApplications = lib.mkOption {
          description = "per-host default applications, MIME type -> desktop file(s).";
          # per-host default apps
          type = lib.types.attrsOf (lib.types.either lib.types.str (lib.types.listOf lib.types.str));
          default = { };
        };
      };
    };
  };

  config = lib.mkIf cfg.enable {
    # portal is only necessary on desktops
    xdg.portal.enable = config.services.graphical-desktop.enable;
    xdg.mime = {
      enable = true;
      defaultApplications = cfg.defaultApplications;
    };
    xdg.icons.enable = true;
    xdg.menus.enable = true;
    xdg.autostart.enable = true;
  };

}
