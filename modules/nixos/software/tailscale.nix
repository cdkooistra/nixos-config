{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.software.tailscale;
in
{
  options.software.tailscale = lib.mkOption {
    description = "Tailscale VPN client, with optional SSH, systray, OAuth and Serve.";
    default = { };
    type = lib.types.submodule {
      options = {
        enable = lib.mkEnableOption "Tailscale";
        ssh = lib.mkEnableOption "Tailscale SSH";
        systray = lib.mkEnableOption "Tailscale system tray";

        auth = lib.mkOption {
          description = "Authenticate with an OAuth client secret instead of logging in by hand.";
          default = { };
          type = lib.types.submodule {
            options = {
              enable = lib.mkEnableOption "OAuth";
              file = lib.mkOption {
                type = lib.types.nullOr lib.types.path;
                default = null;
                description = "File containing auth key for Tailscale with OAuth 2.0";
              };
              params = lib.mkOption {
                type = lib.types.attrs;
                default = { };
                description = "Extra parameters to pass after auth key, always check with https://search.nixos.org/options?channel=unstable&query=services.tailscale#show=option%253Aservices.tailscale.authKeyParameters";
              };
              tags = lib.mkOption {
                type = lib.types.listOf lib.types.str;
                default = [ ];
                description = "During OAuth, define tags to use for advertising system, e.g. [ \"tag:server\" ]";
              };
            };
          };
        };

        serve = lib.mkOption {
          description = "Tailscale Serve for local services.";
          default = { };
          type = lib.types.submodule {
            options = {
              enable = lib.mkEnableOption "Tailscale Serve";
              services = lib.mkOption {
                type = lib.types.attrs;
                default = { };
                description = "Services to configure for Tailscale Serve";
              };
            };
          };
        };
      };
    };
  };

  config = lib.mkIf cfg.enable {
    age.secrets = lib.mkIf cfg.auth.enable {
      tailscale.file = cfg.auth.file;
    };

    services.tailscale = {
      enable = true;
      openFirewall = true;
      package = pkgs.unstable.tailscale;

      # todo, make an option for operator?
      extraSetFlags = lib.concatLists [
        [ "--operator=connor" ]
        (lib.optional cfg.ssh "--ssh")
      ];

      # extraUpFlags is only specified when auth key is defined
      extraUpFlags = lib.optional (
        cfg.auth.tags != [ ]
      ) "--advertise-tags=${lib.concatStringsSep "," cfg.auth.tags}";

      # configure auth
      authKeyFile = lib.mkIf cfg.auth.enable config.age.secrets.tailscale.path;
      authKeyParameters = lib.mkIf cfg.auth.enable cfg.auth.params;

      # configure local services for Tailscale Serve
      serve = lib.mkIf cfg.serve.enable {
        enable = true;
        services = cfg.serve.services;
      };
    };
  };
}
