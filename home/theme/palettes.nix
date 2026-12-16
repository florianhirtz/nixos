# Your two color themes. This is the only place colors are defined.
#
# Both palettes have the same keys (roles), so every program just asks for
# e.g. `theme.fg` and gets the right color for the active mode.
# Values are hex without "#". Change a value, run `rebuild`, done.
let
  # Fills in the base16 view (used by Neovim) from the roles below.
  withBase16 =
    p:
    p
    // {
      base16 = {
        base00 = p.bg;
        base01 = p.surface;
        base02 = p.overlay;
        base03 = p.muted;
        base04 = p.subtle;
        base05 = p.fg;
        base06 = p.fgStrong;
        base07 = p.fgStrongest;
        base08 = p.red;
        base09 = p.orange;
        base0A = p.yellow;
        base0B = p.green;
        base0C = p.cyan;
        base0D = p.blue;
        base0E = p.magenta;
        base0F = p.brightRed;
      };
    };
in
{
#  ---- Light: Cardboard (github.com/ErikHilbert1/cardboard-theme) -----------
  light = withBase16 {
    variant = "light"; # tells GTK/Qt/foot which way to lean

    bg = "e5dfd3"; # main background ("paper")
    surface = "cccac2"; # raised surfaces, headers, status lines
    overlay = "b3b5b2"; # selections, inactive borders, bar tiles
    muted = "82949e"; # comments, placeholders, dim text
    subtle = "687677"; # secondary text
    fg = "4a5353"; # text, borders, focus ("ink")
    fgStrong = "3e4646";
    fgStrongest = "323939";

    bar = "82949e"; # bar background
    barFg = "e5dfd3"; # text directly on the bar (window title)
    bevelLight = "a1acae"; # bar bevel edges
    bevelDark = "687677";
    shadow = "4a5353"; # window shadow

    red = "896d6d";
    orange = "897b6d";
    yellow = "89896d";
    green = "6d896d";
    cyan = "6d8989";
    blue = "6d6d89";
    magenta = "896d89";

    brightRed = "a38989";
    brightYellow = "a3a389";
    brightGreen = "89a389";
    brightCyan = "89a3a3";
    brightBlue = "8989a3";
    brightMagenta = "a389a3";

    wallpaper = null; # or e.g. ./wallpapers/light.png (then `git add` it)
  };


  # ---- Dark: "Cardboard night", a dark take on the same desaturated hues ----
  # Not from the original repo: a starting point, tune it to taste.
  dark = withBase16 {
    variant = "dark";

    bg = "262b2b";
    surface = "323838";
    overlay = "434b4b";
    muted = "74858d";
    subtle = "9aa5a6";
    fg = "d9d3c7";
    fgStrong = "e5dfd3";
    fgStrongest = "f0ebe2";

    bar = "323a3d";
    barFg = "d9d3c7";
    bevelLight = "4a5558";
    bevelDark = "1c2020";
    shadow = "000000";

    red = "b39393";
    orange = "b3a393";
    yellow = "b3b393";
    green = "93b393";
    cyan = "93b3b3";
    blue = "9393b3";
    magenta = "b393b3";

    brightRed = "c9afaf";
    brightYellow = "c9c9af";
    brightGreen = "afc9af";
    brightCyan = "afc9c9";
    brightBlue = "afafc9";
    brightMagenta = "c9afc9";

    wallpaper = null;
  };
}
