{
  config,
  pkgs,
  lib,
  ...
}:

{
  options.software.espanso = lib.mkOption {
    description = "Espanso text expander (Wayland build). Its config is linked by home-manager.";
    default = { };
    type = lib.types.submodule {
      options = {
        enable = lib.mkEnableOption "Espanso";
      };
    };
  };

  config = lib.mkIf config.software.espanso.enable {
    services.espanso = {
      enable = true;
      package = pkgs.unstable.espanso-wayland;
    };

    environment.systemPackages = with pkgs; [
      unstable.espanso-wayland
    ];
  };
}
