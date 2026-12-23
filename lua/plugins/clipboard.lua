return {
	"gbprod/yanky.nvim",
	opts = {
		ring = { storage = "shada" },
		highlight = { timer = 250 },
	},
	init = function()
		vim.keymap.set({ "n", "x" }, "p", "<Plug>(YankyPutAfter)")
		vim.keymap.set({ "n", "x" }, "P", "<Plug>(YankyPutBefore)")
		vim.keymap.set("n", "<C-j>", "<Plug>(YankyCycleForward)")
		vim.keymap.set("n", "<C-k>", "<Plug>(YankyCycleBackward)")
	end,
}
