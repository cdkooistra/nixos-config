{
  pkgs,
  ...
}:

{
  imports = [
    ./apps
    ./dev
    ./gui
    ./shell
    ./xdg.nix
    ../../../config/ssh.nix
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
}
