#
# Hermes, the messenger of the gods, manages primarily services to use across my network.
#

{
  mkHost,
  network,
  secrets,
  ...
}:

mkHost {
  name = "hermes";
  arch = "x86_64-linux";
  channel = "stable";

  system =
    { pkgs, ... }:
    {
      age = {
        identityPaths = [
          "/home/connor/.ssh/id_ed25519"
        ];
        secrets.passwd.file = "${secrets}/passwd.age";
      };

      graphics.amd.enable = true;

      software = {
        docker.enable = true;

        tailscale = {
          enable = true;
          ssh = true;

          auth = {
            enable = true;
            file = "${secrets}/tailscale.age";
            params = {
              preauthorized = true;
              ephemeral = false;
            };
            tags = [ "tag:server" ];
          };

          serve = {
            enable = false;
            # services = {
            #   # set up some basic server using: python3 -m http.server 8080
            #   example-web-server = {
            #     endpoints = {
            #       # service endpoint with port 443 linked to local endpoint with port 8080
            #       "tcp:443" = "http://localhost:8080";
            #     };
            #     advertised = true; # this is the default case, understand now, remove later
            #   };
            # };
          };
        };

        restic = {
          enable = true;

          repositories = {
            sisyphus = {
              url = "sftp:connor@sisyphus:/run/media/connor/Storage/restic-backups";
              passwordFile = "${secrets}/backup-repos.age";
              # backup jobs run as root (specify known_hosts, otherwise this errs)
              extraOptions = [
                "sftp.command='ssh connor@sisyphus -i /home/connor/.ssh/id_ed25519 -o UserKnownHostsFile=/home/connor/.ssh/known_hosts -s sftp'"
              ];
            };
            s3 = {
              url = "s3:${network.s3.endpoint}/${network.s3.bucket}/restic";
              passwordFile = "${secrets}/backup-repos.age";
              environmentFile = "${secrets}/s3.age";
            };
          };

          backups = {
            immich = {
              repositories = [
                "sisyphus"
                "s3"
              ];
              schedule = "18:30";
              paths = [
                "/mnt/data/immich"
                "/run/restic-dumps/immich.sql"
              ];
              backupPrepareCommand = ''
                mkdir -p /run/restic-dumps
                ${pkgs.util-linux}/bin/runuser -u immich -- ${pkgs.postgresql_16}/bin/pg_dump immich > /run/restic-dumps/immich.sql
              '';
              backupCleanupCommand = ''
                rm -f /run/restic-dumps/immich.sql
              '';
            };

            solidtime = {
              repositories = [
                "sisyphus"
                "s3"
              ];
              schedule = "18:00";
              paths = [ "/run/restic-dumps/solidtime.sql" ];
              backupPrepareCommand = ''
                mkdir -p /run/restic-dumps
                ${pkgs.docker}/bin/docker exec solidtime-database sh -c 'pg_dump -U "$POSTGRES_USER" "$POSTGRES_DB"' > /run/restic-dumps/solidtime.sql
              '';
              backupCleanupCommand = ''
                rm -f /run/restic-dumps/solidtime.sql
              '';
              notify = {
                onSuccess = ''echo "$BACKUP_JOB succeeded"'';
                onFailure = ''echo "$BACKUP_JOB failed"'';
              };
            };
          };
        };
      };

      services = {
        solidtime = {
          enable = true;
          dir = "/srv/solidtime";
          port = 8000;
          secretFile = "${secrets}/solidtime.age";
          version = "0.24.0";

          tailscale = {
            enable = true;
            hostname = "solidtime";
            tailnet = network.tailnet;
            magicdns = false;
            serve = {
              "/" = "http://127.0.0.1:8000";
            };
          };
        };

        immich-service = {
          enable = true;
          dir = "/srv/immich";
          dataDir = "/mnt/data/immich";
          secretFile = "${secrets}/immich.age";

          tailscale = {
            enable = true;
            hostname = "immich";
            tailnet = network.tailnet;
            serve = {
              "/" = "http://172.17.0.1:2283";
            };
          };
        };

        stirling = {
          enable = true;
          dir = "/srv/stirling";
          secretFile = "${secrets}/stirling.age";

          tailscale = {
            enable = true;
            hostname = "pdf";
            tailnet = network.tailnet;
            serve = {
              "/" = "http://172.17.0.1:8080";
            };
          };
        };

        forgejo-service = {
          enable = true;
          port = 8090;
          dir = "/srv/forgejo";
          secretFile = "${secrets}/forgejo.age";

          tailscale = {
            enable = true;
            hostname = "git";
            tailnet = network.tailnet;
            serve = {
              "/" = "http://172.17.0.1:8090";
            };
          };
        };

        homepage = {
          enable = true;
          port = 8100;
          dir = "/srv/homepage";
          secretFile = "${secrets}/homepage.age";

          tailscale = {
            enable = true;
            hostname = "home";
            tailnet = network.tailnet;
            serve = {
              "/" = "http://172.17.0.1:8100";
            };
          };
        };

        opengym = {
          enable = true;
          dir = "/srv/opengym";
          port = 8110;
          secretFile = "${secrets}/opengym.age";
          version = "1.4.7";

          tailscale = {
            enable = true;
            hostname = "opengym";
            tailnet = network.tailnet;
            magicdns = false;
            serve."/" = "http://127.0.0.1:80";
          };
        };

        # healthchecks
        hc = {
          enable = true;
          dir = "/srv/hc";
          secretFile = "${secrets}/hc.age";
          tailscale = {
            enable = true;
            hostname = "hc";
            tailnet = network.tailnet;
            serve."/" = "http://172.17.0.1:8120";
          };
        };

        browsers = {
          enable = false;

          instances = {
            idleon = {
              dir = "/srv/browsers/idleon";
              secretFile = "${secrets}/browsers-idleon.age";

              tailscale = {
                enable = true;
                hostname = "idleon";
                tailnet = network.tailnet;
                serve = {
                  "/" = "http://127.0.0.1:3000";
                };
                magicdns = false;
              };
            };
          };
        };
      };

      system = {
        openssh = {
          enable = true;
          ports = [ 22 ];
        };
        xdg = {
          enable = true;
          userDirs.enable = false;
        };
      };

      systemd.targets = {
        sleep.enable = false;
        suspend.enable = false;
        hibernate.enable = false;
        hybrid-sleep.enable = false;
      };

      boot.loader = {
        systemd-boot.enable = true;
        efi.canTouchEfiVariables = true;
      };

      hardware.enableAllFirmware = true;

      system.stateVersion = "25.05";
    };
}
