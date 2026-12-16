{
  config,
  lib,
  pkgs,
  ...
}:

# Light/dark mode switch.
#
#  - `theme.mode` (set in hosts/desktop/configuration.nix) is the mode you boot into.
#  - Every rebuild also builds the *other* mode as a NixOS "specialisation".
#  - `theme-toggle` switches between the two in a few seconds, no rebuild.
#
# The colors themselves live in home/theme/palettes.nix.
let
  cfg = config.theme;
  other = if cfg.mode == "light" then "dark" else "light";

  toggle = pkgs.writeShellApplication {
    name = "theme-toggle";
    runtimeInputs = with pkgs; [
      coreutils
      procps
    ];
    text = ''
      current=$(cat /etc/theme-mode)
      want=''${1:-}
      if [ -z "$want" ]; then
        if [ "$current" = dark ]; then want=light; else want=dark; fi
      fi
      [ "$want" = "$current" ] && { echo "already $want"; exit 0; }

      # The default mode is the base system, the other one is the specialisation.
      if [ "$want" = "${cfg.mode}" ]; then
        sudo /nix/var/nix/profiles/system/bin/switch-to-configuration test
      else
        sudo /nix/var/nix/profiles/system/specialisation/${other}/bin/switch-to-configuration test
      fi

      # Tell running programs to pick up the new colors
      if [ "$want" = dark ]; then pkill -USR1 -x foot || true; else pkill -USR2 -x foot || true; fi
      pkill -USR2 -x waybar || true                         # reload bar style
      command -v makoctl >/dev/null && makoctl reload || true
      command -v hyprctl >/dev/null && hyprctl reload >/dev/null || true
      command -v tmux >/dev/null && tmux source-file ~/.config/tmux/tmux.conf 2>/dev/null || true
      echo "switched to $want"
    '';
  };
in
{
  options.theme = {
    mode = lib.mkOption {
      type = lib.types.enum [
        "light"
        "dark"
      ];
      default = "light";
      description = "Color mode the system boots into.";
    };
    # Internal: the mode this particular build shows. Equal to `mode` for the
    # base system, flipped in the specialisation. Don't set it yourself.
    active = lib.mkOption {
      type = lib.types.enum [
        "light"
        "dark"
      ];
      default = cfg.mode;
      internal = true;
    };
  };

  config = {
    environment.etc."theme-mode".text = cfg.active;
    environment.systemPackages = [ toggle ];

    # The other mode, prebuilt. Also shows up as an extra entry in GRUB.
    specialisation.${other}.configuration.theme.active = lib.mkForce other;

    # Let theme-toggle switch without a password prompt (only these two commands)
    security.sudo.extraRules = [
      {
        groups = [ "wheel" ];
        commands = [
          {
            command = "/nix/var/nix/profiles/system/bin/switch-to-configuration test";
            options = [ "NOPASSWD" ];
          }
          {
            command = "/nix/var/nix/profiles/system/specialisation/${other}/bin/switch-to-configuration test";
            options = [ "NOPASSWD" ];
          }
        ];
      }
    ];
  };
}
