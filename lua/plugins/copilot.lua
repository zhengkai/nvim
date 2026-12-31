return {
	"github/copilot.vim",
	init = function()
		vim.g.copilot_no_tab_map = true
		vim.keymap.set("i", "<Esc>c", function()
			return vim.fn["copilot#Accept"]("\r")
		end, {
			silent = true,
			expr = true,
			replace_keycodes = false,
			desc = "Accept Copilot suggestion",
		})
	end,
}
