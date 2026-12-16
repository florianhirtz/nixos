-- Entry point. Everything real lives in lua/config/ (edit live, no rebuild).
vim.g.mapleader = " "
vim.g.maplocalleader = ","
require("config.options")
require("config.keymaps")
require("config.plugins")
require("config.claude")
require("config.lsp")
