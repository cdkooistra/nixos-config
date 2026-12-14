{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.apps.spotify;
in
{
  options.apps.spotify = lib.mkOption {
    description = "Spotify (nixpkgs).";
    default = { };
    type = lib.types.submodule {
      options.enable = lib.mkEnableOption "Spotify";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [ spotify ];
  };
}
