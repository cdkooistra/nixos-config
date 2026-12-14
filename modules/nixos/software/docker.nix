{
  config,
  lib,
  ...
}:

{
  options.software.docker = lib.mkOption {
    description = "Docker as the OCI container backend, with the NVIDIA container toolkit when NVIDIA is enabled.";
    default = { };
    type = lib.types.submodule {
      options = {
        enable = lib.mkOption {
          type = lib.types.bool;
          default = false;
          description = "enable docker";
        };
      };
    };
  };

  config = lib.mkIf config.software.docker.enable {
    hardware.nvidia-container-toolkit.enable = config.graphics.nvidia.enable or false;

    virtualisation = {
      oci-containers.backend = "docker";
      docker = {
        enable = true;
        daemon.settings = {
          features.cdi = true;
        };
      };
    };

    users.users.connor.extraGroups = [ "docker" ];
  };
}
