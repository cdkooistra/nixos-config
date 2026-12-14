{
  config,
  lib,
  ...
}:

let
  service = "pihole";
  cfg = config.services."${service}";
in
{
  options.services."${service}" = lib.mkOption {
    description = "Pi-hole DNS ad blocker (FTL and web UI).";
    default = { };
    type = lib.types.submodule {
      options = {
        enable = lib.mkEnableOption "pi-hole";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    services = {
      pihole-ftl = {
        enable = true;
        settings = {
          dns = {
            upstreams = [
              "9.9.9.11"
              "149.112.112.11"
              "2620:fe::11"
              "2620:fe::fe:11"
            ];
            listeningMode = "ALL";
          };
        };
        lists = [
          {
            url = "https://raw.githubusercontent.com/hagezi/dns-blocklists/main/adblock/pro.txt";
            type = "block";
            enabled = true;
            description = "hagezi blocklist";
          }
          {
            url = "https://raw.githubusercontent.com/kboghdady/youTube_ads_4_pi-hole/refs/heads/master/youtubelist.txt";
            type = "block";
            enabled = true;
            description = "youtube ad blocklist";
          }
        ];
      };
      pihole-web = {
        enable = true;
        ports = [ "443" ];
      };
    };

    # Restrict who can actually reach port 53
    networking.firewall = {
      interfaces = {
        "tailscale0" = {
          allowedTCPPorts = [ 53 ];
          allowedUDPPorts = [ 53 ];
        };
        "enp1s0" = {
          allowedTCPPorts = [ 53 ];
          allowedUDPPorts = [ 53 ];
        };
      };
    };
  };
}
