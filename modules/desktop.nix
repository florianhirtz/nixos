{ pkgs, ... }:

# Hyprland (Wayland tiling WM) started from a console login screen (greetd + tuigreet).
# Hyprland's own settings (keybinds, look) are in home/hyprland.nix.
{
  programs.hyprland = {
    enable = true;
    withUWSM = true; # runs Hyprland as a proper systemd session (recommended on NixOS)
    xwayland.enable = true; # for older X11-only apps
  };

  # Login screen in the console: pick user, type password, Hyprland starts.
  services.greetd = {
    enable = true;
    settings.default_session = {
      command = "${pkgs.tuigreet}/bin/tuigreet --time --remember --asterisks --cmd 'uwsm start hyprland-uwsm.desktop'";
      user = "greeter";
    };
  };

  # Tell Electron/Chromium apps to use Wayland
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  # Screen locker needs a PAM entry to check your password
  security.pam.services.hyprlock = { };

  # File-picker / screen-sharing portals (Hyprland's portal is added by programs.hyprland)
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };

  services.gvfs.enable = true; # trash, mounting USB sticks in file managers
  services.udisks2.enable = true;

  fonts = {
    packages = with pkgs; [
      nerd-fonts.jetbrains-mono # terminal / editor font with icons
      noto-fonts
      noto-fonts-color-emoji
    ];
    fontconfig.defaultFonts.monospace = [ "JetBrainsMono Nerd Font" ];
  };
}
