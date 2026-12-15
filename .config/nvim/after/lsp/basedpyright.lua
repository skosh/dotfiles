---@type vim.lsp.Config
return {
	settings = {
		basedpyright = {
			disableOrganizeImports = true,
			disableTaggedHints = true,
			analysis = {
				diagnosticSeverityOverrides = {
					reportUnusedImport = "none",
					reportUnusedVariable = "none",
					reportUndefinedVariable = "none",
				},
			},
		},
	},
	before_init = function(_, config)
		local venv = config.root_dir
			and vim.fs.find(".venv", {
				path = config.root_dir,
				upward = true,
				type = "directory",
				stop = vim.uv.os_homedir(),
			})[1]
		local python = venv and vim.fs.joinpath(venv, "bin", "python")
		config.settings.python = config.settings.python or {}
		config.settings.python.pythonPath = python and vim.uv.fs_stat(python) and python or nil
	end,
}
