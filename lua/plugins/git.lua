return {
	"lewis6991/gitsigns.nvim",
	opts = {
		signcolumn = false,
		numhl = true,
		on_attach = function(buf)
			local gs = require("gitsigns")
			vim.keymap.set("n", "<leader>gt", function()
				gs.toggle_signs()
				gs.toggle_current_line_blame()
			end, { buf = buf, desc = "Toggle Git signs and blame" })
			vim.keymap.set("n", "<leader>gb", function()
				gs.blame_line({ full = true })
			end, { buf = buf, desc = "Blame current line" })
			vim.keymap.set("n", "<leader>gn", function()
				gs.nav_hunk("next")
			end, { buf = buf, desc = "Next Git hunk" })
		end,
	},
}
