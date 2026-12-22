{
  lib,
  config,
  pkgs,
  ...
}:

{
  # osConfig option for home-manager dev configuration
  options.dev = lib.mkOption {
    description = "Dev tooling: Nix LSPs and formatter system-wide, plus direnv, devenv and IDEs for my user.";
    default = { };
    type = lib.types.submodule {
      options = {
        enable = lib.mkEnableOption "Development";
        ide.zed.enable = lib.mkEnableOption "Zed IDE" // {
          default = config.dev.enable;
        };
      };
    };
  };

  config = lib.mkIf config.dev.enable {
    environment.systemPackages = with pkgs; [
      # setup lsp and formatter
      nixfmt
      nixd
      nil
      marksman # md lsp
    ];
  };
}
