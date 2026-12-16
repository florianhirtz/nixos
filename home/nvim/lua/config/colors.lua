-- Colors come from home/theme/palettes.nix: Home Manager writes the active
-- palette into vim.g.theme at the top of init.lua. New nvim windows pick up
-- a theme switch; already open ones keep their colors until restarted.
local t = vim.g.theme
if t then
	vim.o.background = t.variant
	require("mini.base16").setup({ palette = t.palette, use_cterm = true })
	vim.g.colors_name = "theme-" .. t.variant
else
	vim.cmd.colorscheme("tokyonight-day") -- fallback if the palette is missing
end
