{
  config,
  lib,
  tailscale,
  ...
}:

let
  service = "hc";
  cfg = config.services.${service};
  domain = "${cfg.tailscale.hostname}.${cfg.tailscale.tailnet}.ts.net";
in
{
  options.services.${service} = lib.mkOption {
    description = "Self-hosted Healthchecks (cron and backup monitoring) behind a Tailscale sidecar.";
    default = { };
    type = lib.types.submodule {
      options = {
        enable = lib.mkEnableOption "Healthchecks";

        dir = lib.mkOption {
          type = lib.types.str;
          description = "directory for tailscale sidecar state";
        };

        port = lib.mkOption {
          type = lib.types.port;
          default = 8120;
          description = "port for Healthchecks";
        };

        secretFile = lib.mkOption {
          type = lib.types.path;
          description = "path to age-encrypted env file with SECRET_KEY and TS_AUTHKEY";
        };

        tailscale = tailscale.option;
      };
    };
  };

  config = lib.mkIf cfg.enable {
    age.secrets.${service}.file = cfg.secretFile;

    services.healthchecks = {
      enable = true;
      # the sidecar reaches the host over docker0, so localhost is not enough
      listenAddress = "0.0.0.0";
      port = cfg.port;
      settingsFile = config.age.secrets.${service}.path;
      settings = {
        SITE_ROOT = "https://${domain}";
        # tailscale serve terminates HTTPS; without this, logins fail the CSRF check
        SECURE_PROXY_SSL_HEADER = "HTTP_X_FORWARDED_PROTO,https";
      };
    };

    systemd.tmpfiles.rules = tailscale.mkDirectories {
      directory = cfg.dir;
    };

    # create tailscale sidecar container
    virtualisation.oci-containers.containers."${service}-tailscale" = tailscale.mkContainer {
      service = service;
      directory = cfg.dir;
      networks = [ ];
      cfg = cfg.tailscale // {
        envfile = service;
      };
    };

    # allow sidecar to reach host
    networking.firewall.interfaces."docker0".allowedTCPPorts = [ cfg.port ];
  };
}
