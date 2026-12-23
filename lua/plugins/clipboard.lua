local ssh = (vim.env.SSH_TTY or "") ~= ""
	or (vim.env.SSH_CONNECTION or "") ~= ""
	or (vim.env.SSH_CLIENT or "") ~= ""

local function setup_ssh_yank()
	-- WezTerm 允许 OSC 52 写入，忽略读取。p / P 继续使用远端寄存器。
	vim.opt.clipboard:remove("unnamedplus")
	local copy = require("vim.ui.clipboard.osc52").copy("+")
	vim.api.nvim_create_autocmd("TextYankPost", {
		group = vim.api.nvim_create_augroup("SshYank", { clear = true }),
		desc = "Copy SSH yanks to the terminal clipboard via OSC 52",
		callback = function()
			local event = vim.v.event
			if event.operator ~= "y" or event.regname ~= "" then
				return
			end
			local lines = event.regcontents
			if event.regtype == "V" then
				lines[#lines + 1] = "" -- 整行复制保留末尾换行
			end
			copy(lines)
		end,
	})
end

return {
	"gbprod/yanky.nvim",
	opts = {
		ring = { storage = "shada" },
		system_clipboard = { sync_with_ring = not ssh },
		highlight = { timer = 250 },
	},
	init = function()
		if ssh then
			setup_ssh_yank()
		end

		vim.keymap.set({ "n", "x" }, "p", "<Plug>(YankyPutAfter)")
		vim.keymap.set({ "n", "x" }, "P", "<Plug>(YankyPutBefore)")
		vim.keymap.set("n", "<C-j>", "<Plug>(YankyCycleForward)")
		vim.keymap.set("n", "<C-k>", "<Plug>(YankyCycleBackward)")
	end,
}
