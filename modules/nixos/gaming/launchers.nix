{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.gaming.launchers;
  utils = config.gaming.utils;
in
{
  options.gaming.launchers = lib.mkOption {
    description = "Game launchers: Steam, Prism, Bottles and Lutris.";
    default = { };
    type = lib.types.submodule {
      options = {
        steam.enable = lib.mkEnableOption "Steam";
        prism.enable = lib.mkEnableOption "Prism launcher (Minecraft)";
        bottles.enable = lib.mkEnableOption "Bottles (Wine/Proton launcher)";
        lutris.enable = lib.mkEnableOption "Lutris launcher";
      };
    };
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.steam.enable {
      programs.steam = {
        enable = true;
        gamescopeSession.enable = utils.gamescope.enable;
        extraCompatPackages = with pkgs; [
          unstable.proton-ge-bin
        ];

        # this adds these pkgs to the Steam FHS environment
        package = pkgs.steam.override {
          extraPkgs =
            pkgs:
            with pkgs;
            lib.concatLists [
              (lib.optional utils.gamemode.enable gamemode)
              (lib.optional utils.gamescope.enable gamescope)
            ];
        };
      };
    })
    {
      environment.systemPackages =
        with pkgs;
        lib.concatLists [
          (lib.optionals cfg.steam.enable [
            steam-run
            steamcmd
          ])
          (lib.optionals cfg.prism.enable [
            prismlauncher
            openjdk25
          ])
          (lib.optional cfg.bottles.enable unstable.bottles)
          (lib.optional cfg.lutris.enable lutris)
        ];
    }
  ];
}
