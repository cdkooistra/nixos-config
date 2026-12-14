{
  pkgs,
  config,
  ...
}:

{
  imports = [
    ./apps
    ./dev
    ./gui
    ./shell
    ./xdg.nix
    ../../../private/ssh.nix
  ];

  # default user settings
  home = {
    username = "connor";
    homeDirectory = "/home/connor";
    stateVersion = "25.05";
    packages = with pkgs; [
      python3
      # for viewing peripherals
      unstable.cyme
    ];
  };

  programs = {
    # home-manager cli
    # this allows for rebuilding only hm config
    # instead of entire system config
    home-manager.enable = true;
  };

  # available as a function argument in every Home Manager module
  _module.args.mkLink = path: {
    source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.nixos-config/public/modules/home-manager/${path}";
    force = true;
  };
}
