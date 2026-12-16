{ ... }:

# zsh + starship prompt + tmux + fzf and friends
{
  programs.zsh = {
    enable = true;
    autosuggestion.enable = true; # grey suggestions from history, accept with →
    syntaxHighlighting.enable = true;
    enableCompletion = true;
    defaultKeymap = "viins"; # vi keys on the command line (Esc for normal mode)

    history = {
      size = 50000;
      save = 50000;
      ignoreDups = true;
      share = true;
    };

    shellAliases = {
      ls = "eza --group-directories-first";
      ll = "eza -l --git --group-directories-first";
      la = "eza -la --git --group-directories-first";
      lt = "eza --tree --level=2";
      cat = "bat --paging=never";
      v = "nvim";
      lg = "lazygit";

      # NixOS helpers
      rebuild = "sudo nixos-rebuild switch --flake ~/nixos#desktop";
      rebuild-test = "sudo nixos-rebuild test --flake ~/nixos#desktop"; # try without making it the boot default
      nix-update = "nix flake update --flake ~/nixos"; # then run `rebuild`
      nix-clean = "sudo nix-collect-garbage --delete-older-than 14d";
    };

    initContent = ''
      # Ctrl-y accepts the autosuggestion (works in vi insert mode)
      bindkey '^y' autosuggest-accept
      # Ctrl-p / Ctrl-n search history by prefix
      bindkey '^p' history-search-backward
      bindkey '^n' history-search-forward
      # Fast mode switch for vi keys
      KEYTIMEOUT=1
      # Streamlink starts without attached terminal
      twitch() {
        setsid -f streamlink twitch.tv/"$@" >/dev/null 2>&1
      }
    '';
  };

  programs.starship = {
    enable = true;
    settings = {
      add_newline = false;
      character = {
        success_symbol = "[❯](bold green)";
        error_symbol = "[❯](bold red)";
        vimcmd_symbol = "[❮](bold yellow)";
      };
      directory.truncation_length = 3;
      nix_shell.format = "via [❄ $name]($style) ";
    };
  };

  programs.fzf = {
    enable = true; # Ctrl-r history, Ctrl-t files, Alt-c cd
    defaultCommand = "fd --type f --hidden --exclude .git";
  };

  programs.zoxide.enable = true; # `z proj` jumps to ~/code/project
  programs.eza.enable = true;
  programs.bat.enable = true;

  programs.tmux = {
    enable = true;
    prefix = "C-a";
    keyMode = "vi";
    mouse = true;
    baseIndex = 1;
    escapeTime = 0; # no lag when pressing Esc in neovim
    historyLimit = 50000;
    terminal = "tmux-256color";
    extraConfig = ''
      set -ag terminal-overrides ",foot:RGB"
      # Split with | and -, open in the current directory
      bind | split-window -h -c "#{pane_current_path}"
      bind - split-window -v -c "#{pane_current_path}"
      # Move between panes with h j k l
      bind h select-pane -L
      bind j select-pane -D
      bind k select-pane -U
      bind l select-pane -R
      # Resize with H J K L
      bind -r H resize-pane -L 5
      bind -r J resize-pane -D 5
      bind -r K resize-pane -U 5
      bind -r L resize-pane -R 5
      # Copy mode like vim: prefix [ , v to select, y to copy
      bind -T copy-mode-vi v send -X begin-selection
      bind -T copy-mode-vi y send -X copy-pipe-and-cancel "wl-copy"
      bind r source-file ~/.config/tmux/tmux.conf \; display "reloaded"
      set -g status-style "bg=default,fg=white"
      set -g status-right "#S "
    '';
  };

  # direnv + nix-direnv are enabled system-wide in modules/dev-base.nix
}
