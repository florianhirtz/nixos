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
    firefox
    pavucontrol # sound settings
    networkmanagerapplet
    wl-clipboard # wl-copy / wl-paste
    cliphist # clipboard history
    grim # screenshots
    slurp # select a screen region
    brightnessctl
    playerctl
  ];

  programs.git = {
    enable = true;
    # CHANGE ME
    settings = {
      user.name = "florianhirtz";
      user.email = "florianbasil.hirtz@gmail.com";
      init.defaultBranch = "main";
      pull.rebase = true;
    };
  };

  programs.lazygit.enable = true;

  # Dark theme for GTK apps
  gtk = {
    enable = true;
    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };
  };
  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";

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
