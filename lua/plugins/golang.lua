return {
	"ray-x/go.nvim",
	dependencies = {
		"nvim-treesitter/nvim-treesitter",
		"neovim/nvim-lspconfig",
		{ "ray-x/guihua.lua", build = "cd lua/fzy && make" },
	},
	cond = function()
		return vim.fn.executable("gopls") == 1
	end,
	ft = { "go", "gomod" },
	opts = {
		goimports = "gopls",
		gofmt = "gopls",
		lsp_cfg = false,
		lsp_keymaps = false,
		dap_debug_vt = false, -- 由 nvim-dap-virtual-text 统一管理
	},
	config = function(_, opts)
		require("go").setup(opts)
		vim.api.nvim_create_autocmd("FileType", {
			pattern = "go",
			callback = function(ev)
				vim.keymap.set("n", "<Esc>e", function()
					require("go.iferr").run()
				end, { buf = ev.buf, silent = true, desc = "Go generate if err" })
			end,
		})
	end,
}
