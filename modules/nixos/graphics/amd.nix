{
  config,
  lib,
  ...
}:

let
  cfg = config.graphics.amd;
in
{
  options.graphics.amd = lib.mkOption {
    description = "AMD GPU drivers (amdgpu).";
    default = { };
    type = lib.types.submodule {
      options = {
        enable = lib.mkEnableOption "enable AMD drivers";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    services.xserver.videoDrivers = [ "amdgpu" ];
  };
}
