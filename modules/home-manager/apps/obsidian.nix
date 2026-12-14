{
  config,
  lib,
  ...
}:

let
  cfg = config.apps.obsidian;
in
{
  options.apps.obsidian = lib.mkOption {
    description = "Obsidian (Flatpak).";
    default = { };
    type = lib.types.submodule {
      options.enable = lib.mkEnableOption "Obsidian";
    };
  };

  config = lib.mkIf cfg.enable {
    services.flatpak.packages = [ "md.obsidian.Obsidian" ];
  };
}
