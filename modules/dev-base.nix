{ pkgs, username, ... }:

# Hooks for development work. The actual toolchains (Python, R, Snakemake, ...)
# live per project in a flake devShell (see templates/research), not here.
{
  # ---- Docker with GPU access --------------------------------------------
  virtualisation.docker = {
    enable = true;
    # CDI lets containers request the GPU:
    #   docker run --rm --device nvidia.com/gpu=all ubuntu nvidia-smi
    daemon.settings.features.cdi = true;
  };
  hardware.nvidia-container-toolkit.enable = true;
  users.users.${username}.extraGroups = [ "docker" ];

  # ---- Run prebuilt binaries (pip wheels, conda, VS Code server, ...) ------
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc.lib
      zlib
      openssl
      libGL
      glib
      libx11
    ];
  };

  # ---- Per-folder environments: `cd project` loads its devShell -----------
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true; # caches the shell so it's instant after the first load
  };

  # ---- Binary caches so CUDA packages (e.g. PyTorch) aren't compiled locally ----
  nix.settings = {
    substituters = [ "https://cache.nixos-cuda.org" ];
    trusted-public-keys = [ "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M=" ];
  };
}
