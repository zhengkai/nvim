return {
	-- "https://codeberg.org/andyg/leap.nvim",
	"https://git.disroot.org/andyg/leap.nvim",
	keys = {
		{
			"<leader>l",
			function()
				require("leap").leap({ windows = { vim.api.nvim_get_current_win() } })
			end,
			desc = "Leap in current window",
		},
	},
}
