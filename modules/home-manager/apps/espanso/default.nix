{
  lib,
  osConfig,
  mkLink,
  ...
}:

{
  config = lib.mkIf osConfig.software.espanso.enable {
    xdg.configFile = {
      # in contrast to how .../gui/de/dux checks individual files, espanso tracks changes through its folder:
      "espanso" = mkLink "apps/espanso";
    };
  };
}
