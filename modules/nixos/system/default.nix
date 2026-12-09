{ pkgs, ... }:

{
  imports = [
    ./audio.nix
    ./age.nix
    ./appformats.nix
    ./locale.nix
    ./networking.nix
    ./ssh.nix
    ./user.nix
    ./xdg.nix
  ];

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nixpkgs.config.allowUnfree = true;

  # enable this setting to solve some issues with unpatched dynamic binaries
  # by doing some workaround for the dynamic linker
  programs.nix-ld.enable = true;

  environment.systemPackages = with pkgs; [
    # quick nixpkgs search
    nix-search-cli
  ];
}
