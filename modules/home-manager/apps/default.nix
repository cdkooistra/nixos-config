{ osConfig, ... }:
{
  imports = [
    ./discord.nix
    ./espanso.nix
    ./obsidian.nix
    ./onlyoffice.nix
    ./pinta.nix
    ./proton.nix
    ./rustconn.nix
    ./slack.nix
    ./signal.nix
    ./spotify.nix
    ./tailscale.nix
    ./zen.nix
  ];

  services.flatpak = {
    # keep flatpaks updated, this code has to live where the apps are (in hm)
    update = {
      onActivation = false;
      auto = {
        enable = true;
        onCalendar = osConfig.system.appformats.flatpak.updateSchedule;
      };
    };
    uninstallUnused = true;
  };
}
