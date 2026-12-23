local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
	local repo = "https://github.com/folke/lazy.nvim.git"
	local result = vim.system({ "git", "clone", "--filter=blob:none", "--branch=stable", repo, lazypath }):wait()
	if result.code ~= 0 then
		error("Failed to install lazy.nvim: " .. result.stderr)
	end
end
vim.opt.rtp:prepend(lazypath)

vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

require("lazy").setup({
	spec = { { import = "plugins" } },
	change_detection = { enabled = false },
	install = { colorscheme = { "vscode" } },
	checker = { enabled = false },
})
