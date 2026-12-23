return {
	{
		"nvim-treesitter/nvim-treesitter",
		branch = "main",
		lazy = false,
		build = function()
			-- 让无界面的 Lazy restore 等待解析器编译结束。
			local ok = require("nvim-treesitter").update(nil, { max_jobs = 2 }):wait(300000)
			assert(ok, "Tree-sitter update failed. Check :messages and :checkhealth nvim-treesitter")
		end,

		config = function()
			local ensure_installed = {
				"bash", "c", "cpp", "css", "go", "html",
				"javascript", "json", "proto", "lua",
				"python", "rust", "typescript", "vim",
				"vimdoc", "yaml", "nix", "scss",
				"gomod", "gosum", "gowork", "gotmpl", "sql",
				"comment",
			}

			-- 安装 parser，限制并发
			require("nvim-treesitter").install(
				ensure_installed,
				{ max_jobs = 2 }
			)

			vim.api.nvim_create_user_command("TSInstallAll", function()
				require("nvim-treesitter").install("all", {
					max_jobs = 4,
					summary = true,
				})
			end, {})

			-- 文件类型和解析器名称并不总是相同，例如 sh → bash。
			vim.treesitter.language.register("sql", "mysql")
			vim.api.nvim_create_autocmd("FileType", {
				group = vim.api.nvim_create_augroup("UserTreesitter", { clear = true }),
				callback = function(ev)
					local lang = vim.treesitter.language.get_lang(ev.match)
					if not lang or not vim.treesitter.get_parser(ev.buf, lang) then
						return -- 异步安装尚未完成时保留原有语法高亮
					end
					if not vim.b[ev.buf].ts_highlight then
						local ok, err = pcall(vim.treesitter.start, ev.buf, lang)
						if not ok then
							vim.notify_once(("Tree-sitter %s 高亮失败，可尝试 :TSUpdate %s\n%s")
								:format(lang, lang, tostring(err):match("[^\n]+")), vim.log.levels.WARN)
							return
						end
					end
					if vim.list_contains(ensure_installed, lang) and vim.api.nvim_get_current_buf() == ev.buf then
						vim.wo.foldmethod = "expr"
						vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
						vim.wo.foldenable = false
					end
				end,
			})
		end,
	},
	{
		"nvim-treesitter/nvim-treesitter-textobjects",
		branch = "main",
		dependencies = {
			"nvim-treesitter/nvim-treesitter",
		},

		config = function()
			require("nvim-treesitter-textobjects").setup({ select = { lookahead = true } })

			local select = require("nvim-treesitter-textobjects.select").select_textobject
			for lhs, capture in pairs({
				af = "@function.outer",
				["if"] = "@function.inner",
				ac = "@class.outer",
				ic = "@class.inner",
			}) do
				vim.keymap.set({ "x", "o" }, lhs, function()
					select(capture, "textobjects")
				end)
			end
		end,
	},
	{
		"nvim-treesitter/nvim-treesitter-context",
		opts = { line_numbers = true },
	},
}
