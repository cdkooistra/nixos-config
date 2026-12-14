{ config, lib, ... }:

let
  cfg = config.apps.zen;
in
{
  options.apps.zen = lib.mkOption {
    description = "Zen browser (Flatpak).";
    default = { };
    type = lib.types.submodule {
      options.enable = lib.mkEnableOption "Zen";
    };
  };

  config = lib.mkIf cfg.enable {
    services.flatpak.packages = [ "app.zen_browser.zen" ];
  };
}
