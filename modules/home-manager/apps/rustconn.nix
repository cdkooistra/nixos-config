{
  config,
  lib,
  ...
}:

let
  cfg = config.apps.rustconn;
in
{
  options.apps.rustconn = lib.mkOption {
    description = "RustConn connection manager (Flatpak).";
    default = { };
    type = lib.types.submodule {
      options = {
        enable = lib.mkEnableOption "rustconn";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    services.flatpak.packages = [
      "io.github.totoshko88.RustConn"
    ];
  };
}
