-- Plugins are installed by Nix (home/neovim.nix); here we only configure them.

require("telescope").setup({})
pcall(require("telescope").load_extension, "fzf")

-- Treesitter: grammars come prebuilt from Nix (withAllGrammars).
-- Highlighting/indent are built into Neovim; turn them on for every filetype
-- that has a parser.
vim.api.nvim_create_autocmd("FileType", {
  callback = function(ev)
    if pcall(vim.treesitter.start, ev.buf) then
      vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})

require("blink.cmp").setup({
  keymap = { preset = "default" }, -- <C-y> accept, <C-n>/<C-p> select, <C-space> open
  completion = { documentation = { auto_show = true } },
  fuzzy = { implementation = "prefer_rust" },
})

require("conform").setup({
  formatters_by_ft = {
    nix = { "nixfmt" },
    lua = { "stylua" },
    python = { "ruff_format" },
    sh = { "shfmt" },
  },
  format_on_save = { timeout_ms = 1000, lsp_format = "fallback" },
})

require("gitsigns").setup()
require("oil").setup()
require("which-key").setup()

require("mini.statusline").setup()
require("mini.pairs").setup()
require("mini.surround").setup()
require("mini.comment").setup()
