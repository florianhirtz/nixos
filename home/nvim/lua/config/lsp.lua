-- Neovim 0.11+ native LSP. Server binaries come from Nix (home/neovim.nix)
-- or from a project's devShell (e.g. R's languageserver), never from Mason.

vim.lsp.enable({
  "nil_ls",
  "lua_ls",
  "pyright",
  "ruff",
  "bashls",
  "marksman",
  "yamlls",
  "jsonls",
  "dockerls",
  "r_language_server", -- only starts if R + languageserver are on PATH (devShell)
})

vim.lsp.config("lua_ls", {
  settings = { Lua = { diagnostics = { globals = { "vim" } } } },
})

vim.diagnostic.config({ virtual_text = true, severity_sort = true })

vim.api.nvim_create_autocmd("LspAttach", {
  callback = function(ev)
    local map = function(keys, fn, desc)
      vim.keymap.set("n", keys, fn, { buffer = ev.buf, desc = desc })
    end
    -- Neovim already maps: K hover, grn rename, gra code action, grr references
    map("gd", vim.lsp.buf.definition, "Go to definition")
    map("<leader>rn", vim.lsp.buf.rename, "Rename")
    map("<leader>ca", vim.lsp.buf.code_action, "Code action")
  end,
})
