local config_files = {
	"tailwind.config.js",
	"tailwind.config.cjs",
	"tailwind.config.mjs",
	"tailwind.config.ts",
}

local function depends_on_tailwind(package_json)
	local file = io.open(package_json, "r")
	if not file then
		return false
	end
	local content = file:read("*a")
	file:close()
	return content:find('"tailwindcss"%s*:') ~= nil
end

local css_import_cache = {}

local function css_imports_tailwind(root)
	if css_import_cache[root] == nil then
		local result = vim.system({
			"rg",
			"--files-with-matches",
			"--glob",
			"*.css",
			"--glob",
			"!node_modules",
			[=[@import\s+["']tailwindcss]=],
			root,
		}):wait(2000)
		if result.code > 1 then
			return false
		end
		css_import_cache[root] = result.code == 0
	end
	return css_import_cache[root]
end

---@type vim.lsp.Config
return {
	root_dir = function(bufnr, on_dir)
		local fname = vim.api.nvim_buf_get_name(bufnr)
		if fname == "" then
			return
		end
		local dir = vim.fs.dirname(fname)
		local home = vim.uv.os_homedir()

		local config = vim.fs.find(config_files, { path = dir, upward = true, stop = home })[1]
		if config then
			return on_dir(vim.fs.dirname(config))
		end

		local package_json = vim.fs.find(function(name, path)
			return name == "package.json" and depends_on_tailwind(vim.fs.joinpath(path, name))
		end, { path = dir, upward = true, stop = home })[1]
		if package_json then
			return on_dir(vim.fs.dirname(package_json))
		end

		local root = vim.fs.root(bufnr, { "package.json", ".git" })
		if root and css_imports_tailwind(root) then
			on_dir(root)
		end
	end,
}
