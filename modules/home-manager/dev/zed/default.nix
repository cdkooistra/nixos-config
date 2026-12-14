{
  lib,
  pkgs,
  osConfig,
  mkLink,
  ...
}:

{
  config = lib.mkIf osConfig.dev.ide.zed.enable {
    xdg.configFile."zed/settings.json" = mkLink "../../../private/zed/settings.json";
    xdg.configFile."zed/keymap.json" = mkLink "dev/zed/keymap.json";

    programs.zed-editor = {
      enable = true;
      package = pkgs.zed-editor;
      defaultEditor = true;
    };
  };
}
