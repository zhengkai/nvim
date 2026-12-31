-- TypeScript 7 起由 tsc 直接提供 LSP，旧版项目仍需 ts_ls 和 tsserver.js。
-- 只在打开 JS/TS 时检查版本，沿用上游的项目根目录和 Deno 排除规则。
local native
local function use_native(buf)
	local package_dir = vim.fs.root(buf, "node_modules/typescript/package.json")
	if package_dir then
		return vim.fn.filereadable(package_dir .. "/lib/tsserver.js") == 0
	end
	if native == nil then
		local result = vim.system({ "tsc", "--version" }, { text = true }):wait(2000)
		local version = vim.version.parse(result.stdout or "")
		native = result.code == 0 and version ~= nil and version.major >= 7
	end
	return native
end

if vim.fn.executable("tsc") == 1 and vim.fn.executable("typescript-language-server") == 1 then
	for _, name in ipairs({ "tsc", "ts_ls" }) do
		local root_dir = vim.lsp.config[name].root_dir
		vim.lsp.config(name, {
			root_dir = function(buf, on_dir)
				if use_native(buf) == (name == "tsc") then
					root_dir(buf, on_dir)
				end
			end,
		})
	end
end
