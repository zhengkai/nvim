local M = {}

local function keymaps(buf)
	local function map(key, fn, desc)
		vim.keymap.set("n", key, fn, { buf = buf, silent = true, desc = desc })
	end

	map("gD", vim.lsp.buf.declaration, "Go to declaration")
	map("gy", vim.lsp.buf.type_definition, "Go to type definition")
	map("gi", vim.lsp.buf.implementation, "Go to implementation")
	map("gd", vim.lsp.buf.definition, "Go to definition")
	map("gr", vim.lsp.buf.references, "Find references")
	map("K", vim.lsp.buf.hover, "Hover documentation")
	map("rn", vim.lsp.buf.rename, "Rename")
	map("[d", function()
		vim.diagnostic.jump({ count = -1 })
	end, "Diagnostic Prev")
	map("]d", function()
		vim.diagnostic.jump({ count = 1 })
	end, "Diagnostic Next")
	map("ca", function()
		vim.lsp.buf.code_action({ apply = true })
	end, "Code action")
	map("gl", vim.diagnostic.open_float, "Show line diagnostic")
end

-- 旧版 ts_ls 冷启动时需要额外时间载入项目。
local format_timeout = { clangd = 1000, gopls = 1000, lua_ls = 1000, tsc = 1000, ts_ls = 6000 }

local function format_on_save(ev)
	for _, client in ipairs(vim.lsp.get_clients({ bufnr = ev.buf })) do
		if format_timeout[client.name] then
			if client.name == "gopls" and vim.bo[ev.buf].filetype == "go" then
				require("lsp.golang").organize_imports(client, ev.buf)
			end
			if client:supports_method("textDocument/formatting", ev.buf) then
				vim.lsp.buf.format({
					bufnr = ev.buf,
					id = client.id,
					timeout_ms = format_timeout[client.name],
				})
			end
			return
		end
	end
end

function M.setup(servers)
	-- 用事件追加个人配置，保留 nvim-lspconfig 的 on_attach 命令。
	local group = vim.api.nvim_create_augroup("UserLsp", { clear = true })
	vim.api.nvim_create_autocmd("LspAttach", {
		group = group,
		callback = function(ev)
			local client = vim.lsp.get_client_by_id(ev.data.client_id)
			if not client or not servers[client.name] then
				return
			end

			keymaps(ev.buf)
			if client.name == "gopls" then
				vim.keymap.set("n", "<C-u>", require("lsp.golang").open_doc, { buf = ev.buf, desc = "Open Go documentation" })
			end
			if format_timeout[client.name] then
				-- LSP 重启或多次附加时，每个缓冲区只保留一次保存回调。
				vim.api.nvim_clear_autocmds({ group = group, event = "BufWritePre", buf = ev.buf })
				vim.api.nvim_create_autocmd("BufWritePre", {
					group = group,
					buf = ev.buf,
					callback = format_on_save,
				})
			end
		end,
	})
end

return M
