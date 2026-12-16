{ hostname, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/boot.nix
    ../../modules/base.nix
    ../../modules/nvidia.nix
    ../../modules/desktop.nix
    ../../modules/dev-base.nix
    ../../modules/theme.nix
  ];

  networking.hostName = hostname;

  # Color mode to boot into.
  # Switch with `theme-toggle`
  theme.mode = "light";

  # Set this to the value from YOUR original /etc/nixos/configuration.nix
  # (the installer writes it). Never change it afterwards, not even when you
  # upgrade to a newer NixOS release. It is not "the version you run".
  system.stateVersion = "26.11";
}
