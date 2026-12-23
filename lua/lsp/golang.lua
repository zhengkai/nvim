local M = {}

function M.open_doc()
	local client = vim.lsp.get_clients({ bufnr = 0, name = "gopls" })[1]
	if not client then
		vim.notify("gopls is not attached", vim.log.levels.WARN)
		return
	end
	local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
	client:request("textDocument/hover", params, function(err, result)
		if err then
			vim.notify(err.message, vim.log.levels.WARN)
			return
		end
		local contents = result and result.contents
		local markdown = type(contents) == "table" and contents.value or contents
		local url = type(markdown) == "string" and markdown:match("%]%((https?://[^%s%)]+)%)")
		if not url then
			vim.notify("Go documentation link not found")
			return
		end
		local _, open_err = vim.ui.open(url)
		if open_err then
			vim.notify(open_err, vim.log.levels.WARN)
		end
	end, 0)
end

function M.organize_imports(client, buf)
	local params = vim.lsp.util.make_range_params(0, client.offset_encoding)
	params.context = { diagnostics = {}, only = { "source.organizeImports" } }
	local response, err = client:request_sync("textDocument/codeAction", params, 1000, buf)
	if not response or response.err then
		local message = err or (response and response.err.message) or "request failed"
		vim.notify("gopls organize imports: " .. message, vim.log.levels.WARN)
		return
	end

	for _, action in ipairs(response.result or {}) do
		if action.edit then
			vim.lsp.util.apply_workspace_edit(action.edit, client.offset_encoding)
		end
		if action.command then
			local command = type(action.command) == "string" and action or action.command
			client:exec_cmd(command, { bufnr = buf })
		end
	end
end

vim.lsp.config("gopls", {
	filetypes = { "go", "gomod" },
	settings = {
		gopls = {
			analyses = {
				unusedparams = true,
				unreachable = true,
				nilness = true,
				shadow = true,
				unusedwrite = true,
			},
			staticcheck = true,
		},
	},
})

return M
