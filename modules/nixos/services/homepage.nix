{
  config,
  lib,
  pkgs,
  tailscale,
  network,
  ...
}:

let
  service = "homepage";
  cfg = config.services."${service}";
  hackernewsCfg = config.services.hackernews;
in
{
  options.services."${service}" = lib.mkOption {
    description = "Homepage dashboard behind a Tailscale sidecar.";
    default = { };
    type = lib.types.submodule {
      options = {
        enable = lib.mkEnableOption "Homepage";

        dir = lib.mkOption {
          type = lib.types.str;
          description = "directory for tailscale sidecar state";
        };

        port = lib.mkOption {
          type = lib.types.int;
          default = 8100;
          description = "port for Homepage";
        };

        secretFile = lib.mkOption {
          type = lib.types.path;
          description = "path to age-encrypted secrets";
        };

        tailscale = tailscale.option;
      };
    };
  };

  config = lib.mkIf cfg.enable {
    services.hackernews.enable = true;

    services.homepage-dashboard = {
      enable = true;
      listenPort = cfg.port;
      allowedHosts = "home.${network.tailnet}.ts.net";
      package = pkgs.unstable.homepage-dashboard;

      settings = {
        layout = {
          Services = {
            style = "row";
            columns = 3;
          };
        };
      };

      widgets = [
        {
          resources = {
            label = "System";
            cpu = true;
            cputemp = true;
            memory = true;
            disk = "/";
            uptime = true;
            units = "metric";
          };
        }
        {
          resources = {
            label = "Storage";
            disk = "/mnt/data";
            units = "metric";
          };
        }
      ];

      services = [
        {
          Services = [
            {
              Immich = {
                href = "https://immich.${network.tailnet}.ts.net";
                icon = "immich.svg";
              };
            }
            {
              Solidtime = {
                href = "https://solidtime.${network.tailnet}.ts.net";
                icon = "solidtime.svg";
              };
            }
            {
              S3 = {
                href = "${network.s3.dashboard}";
                icon = "sh-amazon-s3.svg";
              };
            }
            {
              TV = {
                href = "${network.tv.dashboard}";
                icon = "channels-dvr.svg";
              };
            }
          ];
        }
        {
          Feeds = [
            {
              "Hacker News" = {
                icon = "hacker-news.svg";
                href = "https://news.ycombinator.com/";
                widget = {
                  type = "customapi";
                  url = "http://127.0.0.1:${toString hackernewsCfg.port}/feed.json";
                  display = "dynamic-list";
                  mappings = {
                    name = "title";
                    label = "score";
                    target = "{discussionUrl}";
                    limit = hackernewsCfg.limit;
                  };
                };
              };
            }
          ];
        }
      ];
    };

    age.secrets.${service}.file = cfg.secretFile;

    systemd.tmpfiles.rules = tailscale.mkDirectories {
      directory = cfg.dir;
    };

    # create tailscale sidecar container
    virtualisation.oci-containers.containers."${service}-tailscale" = tailscale.mkContainer {
      service = "${service}";
      directory = cfg.dir;
      networks = [ ];
      cfg = cfg.tailscale // {
        envfile = "${service}";
      };
    };

    # allow sidecar to reach host
    networking.firewall.interfaces."docker0".allowedTCPPorts = [ cfg.port ];
  };
}
