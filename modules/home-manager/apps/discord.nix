{
  config,
  lib,
  ...
}:

let
  cfg = config.apps.discord;
in
{
  options.apps.discord = lib.mkOption {
    description = "Discord (Flatpak).";
    default = { };
    type = lib.types.submodule {
      options.enable = lib.mkEnableOption "Discord";
    };
  };

  config = lib.mkIf cfg.enable {
    services.flatpak.packages = [ "com.discordapp.Discord" ];
  };
}
