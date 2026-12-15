local tailwind_at_rules = {
	"@theme",
	"@utility",
	"@variant",
	"@custom-variant",
	"@source",
	"@plugin",
	"@config",
	"@reference",
	"@apply",
	"@tailwind",
	"@layer",
	"@screen",
}

local function write_custom_data()
	local directives = {}
	for _, name in ipairs(tailwind_at_rules) do
		table.insert(directives, { name = name, description = "Tailwind CSS" })
	end
	local path = vim.fs.joinpath(vim.fn.stdpath("cache"), "cssls-tailwind.json")
	local file = assert(io.open(path, "w"))
	file:write(vim.json.encode({ version = 1.1, atDirectives = directives }))
	file:close()
	return vim.uri_from_fname(path)
end

local lint_settings = { lint = { emptyRules = "ignore" } }

---@type vim.lsp.Config
return {
	settings = {
		css = lint_settings,
		scss = lint_settings,
		less = lint_settings,
	},
	on_init = function(client)
		client:notify("css/customDataChanged", { { write_custom_data() } })
	end,
}
