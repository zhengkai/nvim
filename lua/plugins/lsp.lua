return {
	{
		"neovim/nvim-lspconfig",
		dependencies = { "hrsh7th/cmp-nvim-lsp" },
		config = function()
			vim.opt.signcolumn = "number"
			vim.keymap.set("n", "<C-d>", function()
				local messages = {}
				local line = vim.api.nvim_win_get_cursor(0)[1] - 1
				for _, diag in ipairs(vim.diagnostic.get(0, { lnum = line })) do
					local severity = vim.diagnostic.severity[diag.severity] or "Unknown"
					table.insert(messages, severity .. ": " .. diag.message)
				end
				vim.notify(#messages > 0 and table.concat(messages, "\n\n") or "No diagnostics found for the current line.")
			end, { desc = "Show full line diagnostics" })

			vim.lsp.config("*", { capabilities = require("cmp_nvim_lsp").default_capabilities() })
			require("lsp.python")
			require("lsp.golang")
			require("lsp.cpp")
			require("lsp.lua")
			require("lsp.ts")

			local servers = {
				pyright = "pyright-langserver",
				gopls = "gopls",
				clangd = "clangd",
				ts_ls = "typescript-language-server",
				tsc = "tsc",
				lua_ls = "lua-language-server",
				bashls = "bash-language-server",
			}
			require("lsp.common").setup(servers)
			for name, executable in pairs(servers) do
				if vim.fn.executable(executable) == 1 then
					vim.lsp.enable(name)
				end
			end
		end,
	},
	{
		"ray-x/lsp_signature.nvim",
		opts = { hint_prefix = "🐾 " },
	},
	{
		"rcarriga/nvim-dap-ui",
		main = "dapui",
		dependencies = {
			"mfussenegger/nvim-dap",
			"nvim-neotest/nvim-nio",
		},
		opts = {},
	},
	{
		"theHamsta/nvim-dap-virtual-text",
		dependencies = { "mfussenegger/nvim-dap" },
		opts = { all_frames = true },
	},
}
