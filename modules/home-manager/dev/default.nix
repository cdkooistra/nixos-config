{
  lib,
  pkgs,
  inputs,
  osConfig,
  ...
}:

{
  imports = [ ./zed.nix ];

  config = lib.mkIf osConfig.dev.enable {
    programs = {
      direnv = {
        enable = true;
        silent = true;
        nix-direnv.enable = true;
        config = {
          global.warn_timeout = "0s";
        };
      };
    };

    home = {
      packages = with pkgs; [
        unstable.devenv
        inputs.pi.packages.${pkgs.stdenv.hostPlatform.system}.default
        claude-code
      ];
    };
  };
}
