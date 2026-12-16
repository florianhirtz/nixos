require("claudecode").setup({
	terminal = { provider = "native", split_side = "right", split_width_percentage = 0.4 },
})

local map = function(lhs, rhs, desc, mode)
	vim.keymap.set(mode or "n", lhs, rhs, { desc = desc })
end
map("<leader>ac", "<cmd>ClaudeCode<cr>", "Claude: toggle")
map("<leader>af", "<cmd>ClaudeCodeFocus<cr>", "Claude: focus")
map("<leader>ab", "<cmd>ClaudeCodeAdd %<cr>", "Claude: add buffer")
map("<leader>as", "<cmd>ClaudeCodeSend<cr>", "Claude: send selection", "v")
map("<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", "Claude: accept diff")
map("<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", "Claude: reject diff")
