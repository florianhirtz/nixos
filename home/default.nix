{ pkgs, username, ... }:

# Home Manager: your user's programs and dotfiles.
# Applied together with the system by `sudo nixos-rebuild switch --flake ~/nixos#desktop`.
{
  imports = [
    ./shell.nix
    ./neovim.nix
    ./hyprland.nix
    ./wayland-apps.nix
    ./streamlink.nix
    ./theme
    ./firefox.nix
    ./thunderbird.nix
    ./ai.nix
  ];

  home.username = username;
  home.homeDirectory = "/home/${username}";

  # Same rule as system.stateVersion: set once, never change.
  home.stateVersion = "26.11";

  # Small everyday tools
  home.packages = with pkgs; [
    ripgrep
    fd
    jq
    tree
    btop
    fastfetch
    yazi # terminal file manager
    #firefox
    pavucontrol # sound settings
    networkmanagerapplet
    wl-clipboard # wl-copy / wl-paste
    cliphist # clipboard history
    grim # screenshots
    slurp # select a screen region
    brightnessctl
    playerctl
    zotero
    zoom-us
    vesktop
    feh
    gh
    mupdf
  ];

  programs.git = {
    enable = true;
    settings = {
      user.name = "florianhirtz";
      user.email = "florianbasil.hirtz@gmail.com";
      url."git@github.com:".insteadOf = "https://github.com/";
      gpg.format = "ssh";
      user.signingkey = "~/.ssh/id_ed25519.pub";
      commit.gpgsign = true;
    };
  };

  programs.lazygit.enable = true;

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      "*" = {
        AddKeysToAgent = "yes";
      };
      "github.com" = {
        IdentityFile = "~/.ssh/id_ed25519";
        IdentitiesOnly = "yes";
      };
    };
  };
  services.ssh-agent.enable = true;

  home.pointerCursor = {
    enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Classic";
    size = 24;
    gtk.enable = true;
    hyprcursor.enable = true;
  };

  programs.home-manager.enable = true;
}
