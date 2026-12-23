return {
	"itchyny/lightline.vim",
	init = function()
		vim.g.lightline = {
			colorscheme = "zhengkai",
			inactive = {
				left = { { "readonly" }, { "modified" }, { "filename" }, { "gitbranch" } },
				right = {},
			},
			tabline = {
				left = { { "absolutepath" } },
				right = {},
			},
			subseparator = { left = "│", right = "│" },
			component = {
				filesize = "%{v:lua.LightlineFileSize()}",
				gitbranch = "%{get(b:, 'gitsigns_head', '')}",
				fileformat = " %{&ff}",
				fileencoding = " %{&fenc} ",
			},
			active = {
				left = {
					{ "mode", "paste" },
					{ "readonly" },
					{ "modified" },
					{ "filetype" },
					{ "filesize" },
					{ "gitbranch" },
				},
				right = {
					{ "lineinfo" },
					{ "percent" },
					{ "fileformat", "fileencoding" },
				},
			},
		}

		function _G.LightlineFileSize()
			if vim.bo.buftype ~= "" then
				return ""
			end
			local bytes = vim.fn.getfsize(vim.api.nvim_buf_get_name(0))
			if bytes < 0 then
				return ""
			end
			local grouped = tostring(bytes):reverse():gsub("(%d%d%d)", "%1,"):reverse()
			return (grouped:gsub("^,", ""))
		end
	end,
}
