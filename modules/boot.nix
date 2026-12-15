{ ... }:

# GRUB (UEFI) on NixOS's own 1 GB ESP mounted at /boot.
# Windows keeps its own ESP; os-prober finds it and adds a menu entry.
{
  boot.loader.systemd-boot.enable = false; # the installer may have turned this on

  boot.loader.grub = {
    enable = true;
    efiSupport = true;
    device = "nodev"; # UEFI: install to the ESP, not to a disk's MBR
    useOSProber = true; # adds "Windows Boot Manager" to the menu
    configurationLimit = 10; # keep the last 10 generations in the menu (keeps /boot from filling up)
  };

  boot.loader.efi = {
    canTouchEfiVariables = true;
    efiSysMountPoint = "/boot";
  };

  boot.loader.timeout = 5;

  # Windows keeps the hardware clock in local time; this stops the clock
  # jumping by hours when you switch between the two systems.
  time.hardwareClockInLocalTime = true;

  # Kernel: the 26.11 default (an LTS kernel) is the safest pairing with the
  # NVIDIA driver. For a newer kernel you could set:
  #   boot.kernelPackages = pkgs.linuxPackages_latest;

  boot.tmp.cleanOnBoot = true; # empty /tmp on every boot
}
