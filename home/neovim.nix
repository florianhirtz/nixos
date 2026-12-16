{ config, pkgs, ... }:

# Neovim: Nix installs neovim, plugins and language servers.
# Your Lua config lives in ./nvim/ in this repo and is linked "live", so you can
# edit ~/nixos/home/nvim/lua/... and just restart nvim, no rebuild needed.
#
# Want to bring your existing config instead? Put your Lua modules in
# home/nvim/lua/ and keep init.lua as the entry point. If your config uses
# lazy.nvim that works too; just don't use Mason (install servers below instead).
let
  repoNvim = "${config.home.homeDirectory}/nixos/home/nvim";
in
{
  programs.neovim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;

    # Plugins are installed by Nix (no plugin manager needed)
    plugins = with pkgs.vimPlugins; [
      nvim-lspconfig # server configs for vim.lsp.enable()
      nvim-treesitter.withAllGrammars # syntax highlighting, grammars prebuilt
      telescope-nvim
      telescope-fzf-native-nvim
      plenary-nvim
      blink-cmp # completion
      friendly-snippets
      conform-nvim # format on save
      gitsigns-nvim
      oil-nvim # edit directories like a buffer
      which-key-nvim # shows your keybinds
      mini-nvim # statusline, pairs, surround, ...
      tokyonight-nvim
      nvim-web-devicons
      claudecode-nvim
    ];

    # Language servers & formatters, available only inside neovim.
    # Language-specific ones for projects (e.g. R's languageserver) can also
    # come from the project's devShell.
    extraPackages = with pkgs; [
      # Nix
      nil
      nixfmt
      # Lua
      lua-language-server
      stylua
      # Python
      pyright
      ruff
      # Shell
      bash-language-server
      shellcheck
      shfmt
      # Markdown / YAML / JSON
      marksman
      yaml-language-server
      vscode-langservers-extracted
      # Docker
      dockerfile-language-server
      # Telescope helpers
      ripgrep
      fd
    ];

    # This becomes ~/.config/nvim/init.lua; it just loads your config.
    initLua = builtins.readFile ./nvim/init.lua;
  };

  # Link the lua/ folder straight to the repo (out-of-store = editable live).
  xdg.configFile."nvim/lua".source = config.lib.file.mkOutOfStoreSymlink "${repoNvim}/lua";
}
