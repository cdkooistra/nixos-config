{
  lib,
  config,
  pkgs,
  ...
}:

{
  # osConfig option for home-manager dev configuration
  options.dev = {
    enable = lib.mkEnableOption "Development";
    ide.zed.enable = lib.mkEnableOption "Zed IDE" // {
      default = config.dev.enable;
    };
  };

  config = lib.mkIf config.dev.enable {
    environment.systemPackages = with pkgs; [
      # setup lsp and formatter
      nixfmt
      nixd
    ];
  };
}
