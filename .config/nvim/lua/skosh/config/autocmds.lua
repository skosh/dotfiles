vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("skosh_dash_keyword", { clear = true }),
	pattern = { "css", "scss", "sass", "less", "html" },
	callback = function()
		vim.opt_local.iskeyword:append("-")
	end,
})

vim.api.nvim_create_autocmd("TextYankPost", {
	group = vim.api.nvim_create_augroup("skosh_yank_highlight", { clear = true }),
	callback = function()
		vim.hl.on_yank()
	end,
})

vim.api.nvim_create_autocmd("ColorScheme", {
	group = vim.api.nvim_create_augroup("skosh_tabline_highlights", { clear = true }),
	callback = function()
		Skosh.tabline.set_highlights()
	end,
})

local cursorline_group = vim.api.nvim_create_augroup("skosh_active_cursorline", { clear = true })

vim.api.nvim_create_autocmd("WinNew", {
	group = cursorline_group,
	callback = function()
		if vim.api.nvim_win_get_config(0).relative == "" then
			vim.opt_local.cursorline = vim.go.cursorline
		end
	end,
})

vim.api.nvim_create_autocmd("WinLeave", {
	group = cursorline_group,
	callback = function()
		if vim.wo.cursorline then
			vim.w.skosh_cursorline_suspended = true
			vim.opt_local.cursorline = false
		end
	end,
})

vim.api.nvim_create_autocmd("WinEnter", {
	group = cursorline_group,
	callback = function()
		if vim.w.skosh_cursorline_suspended then
			vim.w.skosh_cursorline_suspended = nil
			vim.opt_local.cursorline = true
		end
	end,
})
