{ hostname, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ../../modules/boot.nix
    ../../modules/base.nix
    ../../modules/nvidia.nix
    ../../modules/desktop.nix
    ../../modules/dev-base.nix
  ];

  networking.hostName = hostname;

  # Set this to the value from YOUR original /etc/nixos/configuration.nix
  # (the installer writes it). Never change it afterwards, not even when you
  # upgrade to a newer NixOS release. It is not "the version you run".
  system.stateVersion = "26.11";
}
