local function bundles_ruby_lsp(root)
	local lockfile = root and io.open(root .. "/Gemfile.lock", "r")
	if not lockfile then
		return false
	end
	local content = lockfile:read("*a")
	lockfile:close()
	return content:find("%sruby%-lsp%s") ~= nil
end

---@type vim.lsp.Config
return {
	cmd = function(dispatchers, config)
		local root = config and config.root_dir
		local cmd = bundles_ruby_lsp(root) and { "bundle", "exec", "ruby-lsp" } or { "ruby-lsp" }
		return vim.lsp.rpc.start(cmd, dispatchers, root and { cwd = config.cmd_cwd or root })
	end,
}
