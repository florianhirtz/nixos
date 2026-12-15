{ config, ... }:

# RTX 4080 Super (Ada): use NVIDIA's open kernel modules, which are the
# recommended choice for Turing and newer, and work best on Wayland.
{
  nixpkgs.config.allowUnfree = true;

  services.xserver.videoDrivers = [ "nvidia" ]; # also used on Wayland

  hardware.graphics = {
    enable = true;
    enable32Bit = true; # Steam / Wine / some games
  };

  hardware.nvidia = {
    open = true;
    modesetting.enable = true; # required for Wayland
    powerManagement.enable = true; # saves VRAM on suspend, avoids broken screens after resume
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
  };

  # Environment variables the Hyprland wiki recommends for NVIDIA
  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "nvidia";
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    NVD_BACKEND = "direct";
  };
}
