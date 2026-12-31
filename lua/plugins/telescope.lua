local function picker(name)
	return function()
		require("telescope.builtin")[name]()
	end
end

local function project_files()
	local builtin = require("telescope.builtin")
	if vim.fn.executable("git") == 1 then
		local ok, err = pcall(builtin.git_files)
		if ok then
			return
		end
		if not tostring(err):find("is not a git directory", 1, true) then
			vim.notify(tostring(err), vim.log.levels.WARN)
		end
	end
	builtin.find_files()
end

return {
	"nvim-telescope/telescope.nvim",
	cmd = "Telescope",
	keys = {
		{ "<C-p>", project_files, desc = "Telescope: Find files (Git priority)" },
		{ "<C-_>", picker("find_files"), desc = "Telescope: Find files (all)" },
		{ "<leader>ff", picker("find_files"), desc = "Telescope: Find files" },
		{ "<leader>fg", picker("live_grep"), desc = "Telescope: Live grep" },
		{ "<leader>fb", picker("buffers"), desc = "Telescope: Find buffers" },
		{ "<leader>fh", picker("help_tags"), desc = "Telescope: Help tags" },
		{ "<leader>fr", picker("oldfiles"), desc = "Telescope: Recent files" },
		{ "<leader>fc", picker("commands"), desc = "Telescope: Commands" },
		{ "<leader>fs", picker("lsp_document_symbols"), desc = "Telescope: LSP document symbols" },
	},
	dependencies = {
		"nvim-lua/plenary.nvim",
		{ "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
	},
	config = function()
		local telescope = require("telescope")
		local actions = require("telescope.actions")
		telescope.setup({
			defaults = {
				file_ignore_patterns = { "%.lock$" },
				mappings = {
					i = { ["<CR>"] = actions.select_vertical },
					n = { ["<CR>"] = actions.select_vertical },
				},
				sorting_strategy = "ascending",
				layout_config = { prompt_position = "top" },
			},
			extensions = {
				fzf = {
					fuzzy = true,
					override_generic_sorter = true,
					override_file_sorter = true,
					case_mode = "smart_case",
				},
			},
		})

		local ok, err = pcall(telescope.load_extension, "fzf")
		if not ok then
			vim.notify_once("Telescope 使用默认排序。可运行 :Lazy build telescope-fzf-native.nvim\n" .. err, vim.log.levels.WARN)
		end
	end,
}
