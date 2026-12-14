{
  config,
  lib,
  pkgs,
  tailscale,
  network,
  ...
}:

let
  service = "solidtime";
  cfg = config.services.${service};
in
{
  options.services.${service} = lib.mkOption {
    description = "Solidtime time tracker containers, optionally behind a Tailscale sidecar.";
    default = { };
    type = lib.types.submodule {
      options = {
        enable = lib.mkEnableOption "Solidtime";

        version = lib.mkOption {
          type = lib.types.str;
          description = "version to use for container";
          default = "latest";
        };

        dir = lib.mkOption {
          type = lib.types.str;
          description = "directory to store Solidtime persistent data";
        };

        port = lib.mkOption {
          type = lib.types.int;
          description = "port";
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
    # retrieve age secret
    age.secrets.${service} = {
      file = cfg.secretFile;
    };

    # create directories
    systemd.tmpfiles.rules = [
      "d ${cfg.dir} 0755 1000 1000 - -"
      "d ${cfg.dir}/data 0755 1000 1000 - -"
      "d ${cfg.dir}/logs 0755 1000 1000 - -"
      "d ${cfg.dir}/db 0700 999 root - -"
    ]
    ++ lib.optionals cfg.tailscale.enable (
      tailscale.mkDirectories {
        directory = cfg.dir;
      }
    );

    # create network
    systemd.services.docker-network-solidtime = {
      serviceConfig.Type = "oneshot";
      wantedBy = [ "multi-user.target" ];
      after = [ "docker.service" ];
      requires = [ "docker.service" ];
      script = ''
        ${pkgs.docker}/bin/docker network inspect solidtime >/dev/null 2>&1 || \
        ${pkgs.docker}/bin/docker network create solidtime
      '';
    };

    # set up containers
    virtualisation.oci-containers.containers = {
      solidtime = {
        autoStart = true;
        image = "solidtime/solidtime:${cfg.version}";
        user = "1000:1000";

        networks = lib.mkIf (!cfg.tailscale.enable) [ "solidtime" ];
        extraOptions = lib.mkIf (cfg.tailscale.enable) [ "--network=container:${service}-tailscale" ];

        environmentFiles = [ config.age.secrets.${service}.path ];
        environment = {
          CONTAINER_MODE = "http";
          AUTO_DB_MIGRATE = "true";
          TRUSTED_HOSTS = "${service}.${network.tailnet}.ts.net";
          APP_URL = "https://${service}.${network.tailnet}.ts.net";
        };

        volumes = [
          "${cfg.dir}/data:/var/www/html/storage/app"
          "${cfg.dir}/logs:/var/www/html/storage/logs"
        ];

        # ports = [ "${toString cfg.port}:8000" ];
        dependsOn = [
          "solidtime-database"
        ]
        ++ (if cfg.tailscale.enable then [ "solidtime-tailscale" ] else [ ]);
      };

      solidtime-scheduler = {
        autoStart = true;
        image = "solidtime/solidtime:${cfg.version}";
        user = "1000:1000";
        networks = [ "solidtime" ];

        environmentFiles = [ config.age.secrets.${service}.path ];
        environment = {
          CONTAINER_MODE = "scheduler";
        };

        volumes = [
          "${cfg.dir}/data:/var/www/html/storage/app"
          "${cfg.dir}/logs:/var/www/html/storage/logs"
        ];

        dependsOn = [ "solidtime-database" ];
      };

      solidtime-queue = {
        autoStart = true;
        image = "solidtime/solidtime:${cfg.version}";
        user = "1000:1000";
        networks = [ "solidtime" ];

        environmentFiles = [ config.age.secrets.${service}.path ];
        environment = {
          CONTAINER_MODE = "worker";
          WORKER_COMMAND = "php /var/www/html/artisan queue:work";
        };

        volumes = [
          "${cfg.dir}/data:/var/www/html/storage/app"
          "${cfg.dir}/logs:/var/www/html/storage/logs"
        ];

        dependsOn = [ "solidtime-database" ];
      };

      solidtime-database = {
        autoStart = true;
        image = "postgres:15";
        networks = [ "solidtime" ];

        environmentFiles = [ config.age.secrets.${service}.path ];

        volumes = [
          "${cfg.dir}/db:/var/lib/postgresql/data"
        ];
      };

      solidtime-gotenberg = {
        autoStart = true;
        image = "gotenberg/gotenberg:8";
        networks = [ "solidtime" ];
      };

      # create tailscale sidecar
      solidtime-tailscale = lib.mkIf cfg.tailscale.enable (
        tailscale.mkContainer {
          service = "${service}";
          directory = cfg.dir;
          networks = [ "solidtime" ];
          cfg = cfg.tailscale // {
            envfile = "${service}";
          };
        }
      );
    };
  };
}
