{ pkgs, ... }:
{
  services.espanso = {
    enable = true;
    package = pkgs.espanso-wayland; # Hyprland needs the Wayland build

    configs.default = {
      # On Wayland espanso can't read the layout from the compositor.
      # Without this, triggers get typed in QWERTY positions.
      keyboard_layout = {
        layout = "us";
        variant = "dvorak";
      };
      show_icon = false;
      show_notifications = false;
      backend = "Clipboard"; # type the result instead of pasting it via the clipboard
    };

    configs.foot = {
      filter_class = "foot";
      enable = false;
    };

    matches.umlaute.matches = [
      {
        trigger = "aae";
        replace = "ä";
        propagate_case = false;
        word = false;
      }
      {
        trigger = "ooe";
        replace = "ö";
        propagate_case = false;
        word = false;
      }
      {
        trigger = "uue";
        replace = "ü";
        propagate_case = false;
        word = false;
      }
      {
        trigger = "Aae";
        replace = "Ä";
        propagate_case = false;
        word = false;
      }
      {
        trigger = "Ooe";
        replace = "Ö";
        propagate_case = false;
        word = false;
      }
      {
        trigger = "Uue";
        replace = "Ü";
        propagate_case = false;
        word = false;
      }
    ];
  };
}
