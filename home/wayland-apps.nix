{ ... }:

# The small programs around Hyprland: terminal, launcher, bar, notifications,
# lock screen and idle handling. Colors follow Tokyo Night.
{
  # ---- Terminal -----------------------------------------------------------
  programs.foot = {
    enable = true;
    server.enable = true; # `footclient` opens instantly
    settings = {
      main = {
        font = "JetBrainsMono Nerd Font:size=11";
        pad = "6x6";
      };
      mouse.hide-when-typing = "yes";
      colors = {
        background = "1a1b26";
        foreground = "c0caf5";
        regular0 = "15161e";
        regular1 = "f7768e";
        regular2 = "9ece6a";
        regular3 = "e0af68";
        regular4 = "7aa2f7";
        regular5 = "bb9af7";
        regular6 = "7dcfff";
        regular7 = "a9b1d6";
        bright0 = "414868";
        bright1 = "f7768e";
        bright2 = "9ece6a";
        bright3 = "e0af68";
        bright4 = "7aa2f7";
        bright5 = "bb9af7";
        bright6 = "7dcfff";
        bright7 = "c0caf5";
      };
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
        background = "1a1b26ee";
        text = "c0caf5ff";
        match = "7aa2f7ff";
        selection = "292e42ff";
        selection-text = "c0caf5ff";
        border = "7aa2f7ff";
      };
      border.width = 2;
    };
  };

  # ---- Status bar -----------------------------------------------------------
  programs.waybar = {
    enable = true;
    systemd.enable = true; # started with the Hyprland session
    settings.main = {
      layer = "top";
      position = "top";
      height = 26;
      modules-left = [ "hyprland/workspaces" "hyprland/window" ];
      modules-center = [ "clock" ];
      modules-right = [ "tray" "cpu" "memory" "pulseaudio" "network" ];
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
        format-icons.default = [ "" "" "" ];
        on-click = "pavucontrol";
      };
      tray.spacing = 8;
    };
    style = ''
      * { font-family: "JetBrainsMono Nerd Font"; font-size: 13px; border: none; border-radius: 0; }
      window#waybar { background: #1a1b26; color: #c0caf5; }
      #workspaces button { padding: 0 6px; color: #565f89; }
      #workspaces button.active { color: #7aa2f7; border-bottom: 2px solid #7aa2f7; }
      #clock, #cpu, #memory, #pulseaudio, #network, #tray, #window { padding: 0 10px; }
    '';
  };

  # ---- Notifications --------------------------------------------------------
  services.mako = {
    enable = true;
    settings = {
      font = "JetBrainsMono Nerd Font 11";
      background-color = "#1a1b26";
      text-color = "#c0caf5";
      border-color = "#7aa2f7";
      border-size = 2;
      default-timeout = 5000;
    };
  };

  # ---- Lock screen ----------------------------------------------------------
  programs.hyprlock = {
    enable = true;
    settings = {
      general.hide_cursor = true;
      background = [
        {
          color = "rgb(1a1b26)";
        }
      ];
      input-field = [
        {
          size = "300, 50";
          position = "0, -40";
          halign = "center";
          valign = "center";
          outer_color = "rgb(7aa2f7)";
          inner_color = "rgb(1a1b26)";
          font_color = "rgb(c0caf5)";
          placeholder_text = "password";
        }
      ];
      label = [
        {
          text = "$TIME";
          font_size = 64;
          color = "rgb(c0caf5)";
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
