{
  config,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    ./solidtime.nix
    ./immich.nix
    ./forgejo.nix
    ./browsers.nix
    ./stirling.nix
    ./pihole.nix
    ./hackernews.nix
    ./homepage.nix
    ./opengym.nix
    ./healthchecks.nix
  ];

  # for containers with version "latest", pull on each (re)start
  options.virtualisation.oci-containers.containers = lib.mkOption {
    type = lib.types.attrsOf (
      lib.types.submodule {
        config.pull = lib.mkDefault "always";
      }
    );
  };

  # this imports the tailscale sidecar only for service.nix files defined in this folder
  config._module.args.tailscale = import ./tailscale-sidecar.nix { inherit config lib pkgs; };
}
