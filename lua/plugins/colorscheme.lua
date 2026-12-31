return {
	"Mofiqul/vscode.nvim",
	lazy = false,
	priority = 1000,
	opts = {
		style = "dark",
		group_overrides = {
			Normal = { bg = "#000000" },
			WinSeparator = { fg = "#666666", bg = "#000000" },
			LineNr = { fg = "#556688", bg = "#000000" },
			CursorLine = { bg = "#444444" },
			ColorColumn = { bg = "#121212" },
			GitSignsAddNr = { fg = "#87ff00", bg = "#005700", bold = true },
			GitSignsChangeNr = { fg = "#ff8700", bg = "#575700", bold = true },
			GitSignsDeleteNr = { fg = "#ff0000", bg = "#570000", bold = true },
		},
	},
	config = function(_, opts)
		require("vscode").setup(opts)
		vim.cmd.colorscheme("vscode")

		-- :help 'colorcolumn' 最多高亮 256 列。
		local columns = { 81 }
		for i = 120, 374 do
			columns[#columns + 1] = i
		end
		vim.opt.colorcolumn = table.concat(columns, ",")
		vim.opt.cursorline = true
		vim.opt.numberwidth = 5
	end,
}
