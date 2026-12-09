{
  lib,
  osConfig,
  mkLink,
  ...
}:

{
  config = lib.mkIf osConfig.gui.de.dux.enable {
    xdg.configFile = {
      "dms/settings.json" = mkLink "gui/de/dux/settings.json";
    }
    // lib.optionalAttrs (osConfig.gui.de.dux.compositor == "niri") {
      "niri/dms/binds.kdl" = mkLink "gui/de/dux/binds.kdl";
      "niri/dms/windowrules.kdl" = mkLink "gui/de/dux/windowrules.kdl";
    };
  };
}
