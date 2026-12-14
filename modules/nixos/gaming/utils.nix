{
  lib,
  config,
  pkgs,
  ...
}:

let
  cfg = config.gaming.utils;
in
{
  options.gaming.utils = lib.mkOption {
    description = "Gaming utilities: gamescope, gamemode, MangoHUD and ProtonUp-Qt.";
    default = { };
    type = lib.types.submodule {
      options = {
        gamescope.enable = lib.mkEnableOption "enable gamescope";
        gamemode.enable = lib.mkEnableOption "enable gamemode";
        mangohud.enable = lib.mkEnableOption "enable MangoHUD";
        protonup.enable = lib.mkEnableOption "enable Protonup QT";
      };
    };
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.gamescope.enable {
      programs.gamescope = {
        enable = true;
        capSysNice = false;
      };

    })

    (lib.mkIf cfg.gamemode.enable {
      programs.gamemode.enable = true;

      # TODO: this is a hardcoded user
      users.users.connor.extraGroups = [ "gamemode" ];
    })

    {
      environment.systemPackages =
        with pkgs;
        lib.concatLists [
          (lib.optional cfg.mangohud.enable mangohud)
          (lib.optional cfg.gamescope.enable gamescope)
          (lib.optional cfg.protonup.enable unstable.protonup-qt)
        ];
    }
  ];
}
