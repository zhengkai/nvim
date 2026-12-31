return {
	"mattn/emmet-vim",
	ft = { "html", "typescript" },
	init = function()
		vim.g.user_emmet_install_global = 0
	end,
	config = function(plugin)
		vim.api.nvim_create_autocmd("FileType", {
			pattern = plugin.ft,
			command = "EmmetInstall",
		})
	end,
}
