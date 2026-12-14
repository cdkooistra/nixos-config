{
  config,
  lib,
  ...
}:

let
  cfg = config.apps.onlyoffice;
in
{
  options.apps.onlyoffice = lib.mkOption {
    description = "ONLYOFFICE desktop editors (Flatpak).";
    default = { };
    type = lib.types.submodule {
      options = {
        enable = lib.mkEnableOption "Onlyoffice";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    services.flatpak.packages = [
      "org.onlyoffice.desktopeditors"
    ];
  };
}
