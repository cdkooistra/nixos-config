{
  lib,
  config,
  ...
}:

let
  cfg = config.gui.de.cosmic;
  wayland = config.graphics.wayland;
in
{
  options.gui.de.cosmic = lib.mkOption {
    description = "COSMIC desktop environment with its greeter.";
    default = { };
    type = lib.types.submodule {
      options = {
        enable = lib.mkEnableOption "COSMIC Desktop Environment";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    services = {
      # COSMIC login manager
      displayManager.cosmic-greeter.enable = true;

      # COSMIC environment
      desktopManager.cosmic = {
        enable = true;
        xwayland.enable = wayland.xwayland.enable;
      };

      system76-scheduler.enable = true;
    };
  };
}
