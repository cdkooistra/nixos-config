{
  config,
  lib,
  ...
}:

let
  cfg = config.apps.pinta;
in
{
  options.apps.pinta = lib.mkOption {
    description = "Pinta image editor (Flatpak).";
    default = { };
    type = lib.types.submodule {
      options = {
        enable = lib.mkEnableOption "Pinta";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    services.flatpak.packages = [
      "com.github.PintaProject.Pinta"
    ];
  };
}
