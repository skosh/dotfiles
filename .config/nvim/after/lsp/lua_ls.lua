---@type vim.lsp.Config
return {
	settings = {
		Lua = {
			hint = {
				enable = true,
				paramType = true,
				paramName = "Disable",
				setType = false,
				semicolon = "Disable",
				arrayIndex = "Disable",
			},
			diagnostics = {
				disable = { "missing-fields" },
			},
		},
	},
}
