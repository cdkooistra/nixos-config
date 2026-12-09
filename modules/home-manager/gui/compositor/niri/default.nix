{
  lib,
  osConfig,
  mkLink,
  ...
}:

{
  config = lib.mkIf osConfig.gui.compositor.niri.enable {
    xdg.configFile."niri/config.kdl" = mkLink "gui/compositor/niri/config.kdl";
  };
}
