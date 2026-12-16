{
  pkgs,
  lib,
  osConfig,
  ...
}:

# Picks the active palette and themes everything that isn't in wayland-apps.nix:
# GTK, Qt, wallpaper, shell tools, Neovim, and Hyprland's colors.
#
# The active palette is handed to every Home Manager module as `theme`,
# so any module can write `{ theme, ... }:` and use `theme.fg`, `theme.bg`, ...
let
  palettes = import ./palettes.nix;
  mode = osConfig.theme.mode; # set in hosts/desktop/configuration.nix, flipped by theme-toggle
  t = palettes.${mode};
  isDark = t.variant == "dark";

  # libadwaita (GTK4) and adw-gtk3 (GTK3) both read these named colors
  adwaitaColors = ''
    @define-color accent_color #${t.fg};
    @define-color accent_bg_color #${t.fg};
    @define-color accent_fg_color #${t.bg};
    @define-color destructive_color #${t.red};
    @define-color destructive_bg_color #${t.red};
    @define-color destructive_fg_color #${t.bg};
    @define-color success_color #${t.green};
    @define-color success_bg_color #${t.green};
    @define-color success_fg_color #${t.bg};
    @define-color warning_color #${t.yellow};
    @define-color warning_bg_color #${t.yellow};
    @define-color warning_fg_color #${t.bg};
    @define-color error_color #${t.red};
    @define-color error_bg_color #${t.red};
    @define-color error_fg_color #${t.bg};
    @define-color window_bg_color #${t.bg};
    @define-color window_fg_color #${t.fg};
    @define-color view_bg_color #${t.bg};
    @define-color view_fg_color #${t.fg};
    @define-color headerbar_bg_color #${t.surface};
    @define-color headerbar_fg_color #${t.fg};
    @define-color headerbar_backdrop_color #${t.bg};
    @define-color sidebar_bg_color #${t.surface};
    @define-color sidebar_fg_color #${t.fg};
    @define-color sidebar_backdrop_color #${t.bg};
    @define-color card_bg_color #${t.surface};
    @define-color card_fg_color #${t.fg};
    @define-color dialog_bg_color #${t.bg};
    @define-color dialog_fg_color #${t.fg};
    @define-color popover_bg_color #${t.bg};
    @define-color popover_fg_color #${t.fg};
  '';
in
{
  _module.args.theme = t // {
    inherit palettes mode;
  };

  # ---- GTK + Qt ----------------------------------------------------------------
  gtk = {
    enable = true;
    theme = {
      name = if isDark then "adw-gtk3-dark" else "adw-gtk3";
      package = pkgs.adw-gtk3;
    };
    iconTheme = {
      name = "Adwaita";
      package = pkgs.adwaita-icon-theme;
    };
    gtk3.extraCss = adwaitaColors;
    gtk4.extraCss = adwaitaColors;
  };
  dconf.settings."org/gnome/desktop/interface" = {
    color-scheme = if isDark then "prefer-dark" else "prefer-light";
    gtk-theme = if isDark then "adw-gtk3-dark" else "adw-gtk3";
  };

  qt = {
    enable = true;
    platformTheme.name = "gtk3"; # Qt apps follow the GTK colors
  };

  # ---- Wallpaper (only when the palette sets one) -------------------------------
  systemd.user.services.swaybg = lib.mkIf (t.wallpaper != null) {
    Unit = {
      Description = "Wallpaper";
      PartOf = [ "graphical-session.target" ];
      After = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.swaybg}/bin/swaybg --mode fill --image ${t.wallpaper}";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  # ---- Hyprland: colors file read by home/hypr/hyprland.lua ---------------------
  xdg.configFile."hypr/theme.lua".text = ''
    return {
      active   = "${t.fg}",
      inactive = "${t.overlay}",
      shadow   = "${t.shadow}",
      bg       = "${t.bg}",
    }
  '';

  # ---- Neovim: palette goes into vim.g.theme, home/nvim/lua/config/colors.lua uses it
  programs.neovim.initLua = lib.mkBefore ''
    vim.g.theme = {
      variant = "${t.variant}",
      palette = {
    ${lib.concatStringsSep "\n" (lib.mapAttrsToList (k: v: "    ${k} = \"#${v}\",") t.base16)}
      },
    }
  '';

  # ---- Shell tools -----------------------------------------------------------
  programs.zsh.autosuggestion.highlight = "fg=#${t.muted}";

  programs.fzf.colors = {
    bg = "-1";
    "bg+" = "#${t.surface}";
    fg = "#${t.fg}";
    "fg+" = "#${t.fg}";
    hl = "#${t.red}";
    "hl+" = "#${t.red}";
    info = "#${t.muted}";
    border = "#${t.overlay}";
    prompt = "#${t.blue}";
    pointer = "#${t.fg}";
    marker = "#${t.green}";
    spinner = "#${t.muted}";
    header = "#${t.cyan}";
  };

  programs.bat.config.theme = "ansi"; # follows foot's colors

  programs.tmux.extraConfig = ''
    set -g status-style "bg=#${t.surface},fg=#${t.fg}"
    set -g window-status-current-style "bg=#${t.overlay},fg=#${t.fg},bold"
    set -g pane-border-style "fg=#${t.overlay}"
    set -g pane-active-border-style "fg=#${t.fg}"
    set -g message-style "bg=#${t.overlay},fg=#${t.fg}"
    set -g mode-style "bg=#${t.overlay},fg=#${t.fg}"
  '';

  programs.lazygit.settings.gui.theme = {
    activeBorderColor = [
      "#${t.fg}"
      "bold"
    ];
    inactiveBorderColor = [ "#${t.muted}" ];
    selectedLineBgColor = [ "#${t.surface}" ];
    optionsTextColor = [ "#${t.blue}" ];
    unstagedChangesColor = [ "#${t.red}" ];
    defaultFgColor = [ "#${t.fg}" ];
  };

  programs.btop = {
    enable = true;
    settings = {
      color_theme = "TTY"; # follows foot's colors
      theme_background = false;
    };
  };
}
