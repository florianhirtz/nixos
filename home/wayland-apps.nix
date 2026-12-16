{ theme, ... }:

# The small programs around Hyprland: terminal, launcher, bar, notifications,
# lock screen and idle handling. Colors: `theme` is the active palette from
# theme/palettes.nix (see theme/default.nix).
let
  t = theme;

  # foot holds BOTH palettes and switches live when theme-toggle signals it
  footColors = p: {
    foreground = p.fg;
    background = p.bg;
    selection-foreground = p.fg;
    selection-background = p.overlay;
    regular0 = if p.variant == "dark" then p.overlay else p.fg;
    regular1 = p.red;
    regular2 = p.green;
    regular3 = p.yellow;
    regular4 = p.blue;
    regular5 = p.magenta;
    regular6 = p.cyan;
    regular7 = if p.variant == "dark" then p.fg else p.overlay;
    bright0 = p.muted;
    bright1 = p.brightRed;
    bright2 = p.brightGreen;
    bright3 = p.brightYellow;
    bright4 = p.brightBlue;
    bright5 = p.brightMagenta;
    bright6 = p.brightCyan;
    bright7 = if p.variant == "dark" then p.fgStrongest else p.bg;
    "16" = p.overlay;
    "17" = p.surface;
  };

  # Raised "cardboard tile" look for bar modules
  tile = ''
    background: #${t.overlay};
    color: #${t.fg};
    border: 1px solid #${t.fg};
    box-shadow: inset 2px -2px 0 0 #${t.surface}, inset -2px 2px 0 0 #${t.bg};
  '';
in
{
  # ---- Terminal -----------------------------------------------------------
  programs.foot = {
    enable = true;
    server.enable = true; # `footclient` opens instantly
    settings = {
      main = {
        font = "JetBrainsMono Nerd Font:size=11";
        pad = "6x6";
        initial-color-theme = t.variant;
      };
      mouse.hide-when-typing = "yes";
      colors-light = footColors t.palettes.light;
      colors-dark = footColors t.palettes.dark;
    };
  };

  # ---- Launcher -----------------------------------------------------------
  programs.fuzzel = {
    enable = true;
    settings = {
      main = {
        font = "JetBrainsMono Nerd Font:size=12";
        terminal = "foot";
        lines = 12;
        width = 40;
      };
      colors = {
        background = "${t.bg}ff";
        text = "${t.fg}ff";
        prompt = "${t.fg}ff";
        placeholder = "${t.muted}ff";
        input = "${t.fg}ff";
        match = "${t.red}ff";
        selection = "${t.surface}ff";
        selection-text = "${t.fg}ff";
        selection-match = "${t.red}ff";
        border = "${t.fg}ff";
      };
      border = {
        width = 3;
        radius = 0;
      };
    };
  };

  # ---- Status bar -----------------------------------------------------------
  programs.waybar = {
    enable = true;
    systemd.enable = true; # started with the Hyprland session
    settings.main = {
      layer = "top";
      position = "top";
      height = 32;
      modules-left = [
        "hyprland/workspaces"
        "hyprland/window"
      ];
      modules-center = [ "clock" ];
      modules-right = [
        "tray"
        "cpu"
        "memory"
        "pulseaudio"
        "network"
      ];
      clock = {
        format = "{:%a %d.%m  %H:%M}";
        tooltip-format = "<tt>{calendar}</tt>";
      };
      cpu.format = " {usage}%";
      memory.format = " {percentage}%";
      network = {
        format-ethernet = "󰈀 {ipaddr}";
        format-wifi = " {essid}";
        format-disconnected = "󰖪 offline";
        on-click = "foot nmtui";
      };
      pulseaudio = {
        format = "{icon} {volume}%";
        format-muted = "󰝟 muted";
        format-icons.default = [
          ""
          ""
          ""
        ];
        on-click = "pavucontrol";
      };
      tray.spacing = 8;
    };
    style = ''
      * { font-family: "JetBrainsMono Nerd Font"; font-size: 13px; border: none; border-radius: 0; min-height: 0; }

      window#waybar {
        background: #${t.bar};
        color: #${t.fg};
        border-bottom: 2px solid #${t.fg};
        box-shadow: inset 0 2px 0 0 #${t.bevelLight}, inset 0 -2px 0 0 #${t.bevelDark};
      }

      #workspaces { margin-left: 4px; }
      #workspaces button { ${tile} padding: 0 8px; margin: 4px 2px; }
      #workspaces button.active { background: #${t.bg}; font-weight: bold; }
      #workspaces button.urgent { background: #${t.brightRed}; }
      #workspaces button:hover { background: #${t.surface}; }

      #window { color: #${t.barFg}; padding: 0 12px; }

      #clock, #cpu, #memory, #pulseaudio, #network, #tray { ${tile} padding: 0 10px; margin: 4px 3px; }
      #network { margin-right: 6px; }

      tooltip { background: #${t.bg}; border: 2px solid #${t.fg}; }
      tooltip label { color: #${t.fg}; }
    '';
  };

  # ---- Notifications --------------------------------------------------------
  services.mako = {
    enable = true;
    settings = {
      font = "JetBrainsMono Nerd Font 11";
      background-color = "#${t.bg}";
      text-color = "#${t.fg}";
      border-color = "#${t.fg}";
      progress-color = "over #${t.overlay}";
      border-size = 2;
      border-radius = 0;
      default-timeout = 5000;
      "urgency=high" = {
        border-color = "#${t.red}";
        background-color = "#${t.surface}";
      };
    };
  };

  # ---- Lock screen ----------------------------------------------------------
  programs.hyprlock = {
    enable = true;
    settings = {
      general.hide_cursor = true;
      background = [
        {
          color = "rgb(${t.bg})";
        }
      ];
      input-field = [
        {
          size = "300, 50";
          position = "0, -40";
          halign = "center";
          valign = "center";
          rounding = 0;
          outline_thickness = 2;
          outer_color = "rgb(${t.fg})";
          inner_color = "rgb(${t.surface})";
          font_color = "rgb(${t.fg})";
          check_color = "rgb(${t.green})";
          fail_color = "rgb(${t.red})";
          placeholder_text = "password";
        }
      ];
      label = [
        {
          text = "$TIME";
          font_size = 64;
          color = "rgb(${t.fg})";
          position = "0, 80";
          halign = "center";
          valign = "center";
        }
      ];
    };
  };

  # ---- Idle: lock after 10 min, screen off after 15 -------------------------
  services.hypridle = {
    enable = true;
    settings = {
      general = {
        lock_cmd = "pidof hyprlock || hyprlock";
        before_sleep_cmd = "loginctl lock-session";
        after_sleep_cmd = "hyprctl dispatch 'hl.dsp.dpms({ action = \"on\" })'";
      };
      listener = [
        {
          timeout = 600;
          on-timeout = "loginctl lock-session";
        }
        {
          timeout = 900;
          on-timeout = "hyprctl dispatch 'hl.dsp.dpms({ action = \"off\" })'";
          on-resume = "hyprctl dispatch 'hl.dsp.dpms({ action = \"on\" })'";
        }
      ];
    };
  };
}
