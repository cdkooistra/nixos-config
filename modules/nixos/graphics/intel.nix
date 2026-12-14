{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.graphics.intel;
in
{
  options.graphics.intel = lib.mkOption {
    description = "Intel GPU drivers with VA-API and oneVPL video acceleration.";
    default = { };
    type = lib.types.submodule {
      options = {
        enable = lib.mkEnableOption "enable Intel drivers";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    services.xserver.videoDrivers = [ "modesetting" ];

    hardware.graphics.extraPackages = with pkgs; [
      intel-vaapi-driver
      vpl-gpu-rt
    ];
  };
}
