{
  config,
  pkgs,
  lib,
  ...
}:

{
  options.software.espanso = {
    enable = lib.mkEnableOption "Espanso";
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
