{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.apps.slack;
in
{
  options.apps.slack = lib.mkOption {
    description = "Slack (nixpkgs).";
    default = { };
    type = lib.types.submodule {
      options.enable = lib.mkEnableOption "Slack";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [ slack ];
  };
}
