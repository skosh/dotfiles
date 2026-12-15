vim.api.nvim_create_user_command("ToggleFormatter", function()
	vim.b.skosh_disable_autoformat = not vim.b.skosh_disable_autoformat
	vim.notify(
		vim.b.skosh_disable_autoformat and "Format on save off for this buffer" or "Format on save on for this buffer"
	)
end, { desc = "Toggle format on save for the current buffer" })
