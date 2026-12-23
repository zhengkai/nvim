vim.lsp.config("pyright", {
	settings = {
		python = {
			analysis = { diagnosticMode = "workspace" },
		},
	},
})
