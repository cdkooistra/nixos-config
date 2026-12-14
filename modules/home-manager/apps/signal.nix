{ config, lib, ... }:

let
  cfg = config.apps.signal;
in
{
  options.apps.signal = lib.mkOption {
    description = "Signal (Flatpak).";
    default = { };
    type = lib.types.submodule {
      options.enable = lib.mkEnableOption "Signal";
    };
  };

  config = lib.mkIf cfg.enable {
    services.flatpak.packages = [ "org.signal.Signal" ];
  };
}
