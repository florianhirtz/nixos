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
      backend = "Inject"; # type the result instead of pasting it via the clipboard
    };

    matches.umlaute.matches = [
      {
        trigger = "aae";
        replace = "ä";
        propagate_case = true;
        word = false;
      }
      {
        trigger = "ooe";
        replace = "ö";
        propagate_case = true;
        word = false;
      }
      {
        trigger = "uue";
        replace = "ü";
        propagate_case = true;
        word = false;
      }
      {
        trigger = "sss";
        replace = "ß";
        word = false;
      }
    ];
  };
}
