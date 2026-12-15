local M = {}

local ROOT_MARKERS = { ".git", "lua", "package.json", "Makefile", "Cargo.toml", "go.mod", "pyproject.toml", "Gemfile" }
local PATH_PARTS = 3

local function root(buf)
	return vim.fs.root(buf, { ROOT_MARKERS }) or vim.fn.getcwd()
end

function M.root_name()
	local dir = root(0)
	if dir == vim.fn.getcwd() then
		return ""
	end
	return "󱉭 " .. vim.fs.basename(dir)
end

function M.pretty_path()
	local path = vim.api.nvim_buf_get_name(0)
	if path == "" or vim.bo.buftype ~= "" then
		return ""
	end
	path = vim.fs.relpath(root(0), path) or vim.fn.fnamemodify(path, ":~")
	local parts = vim.split(path, "/", { plain = true })
	if #parts > PATH_PARTS then
		parts = { "…", unpack(parts, #parts - PATH_PARTS + 1) }
	end
	return table.concat(parts, "/")
end

function M.recording()
	local reg = vim.fn.reg_recording()
	if reg == "" then
		return ""
	end
	return "recording @" .. reg
end

function M.diff()
	local status = vim.b.gitsigns_status_dict
	if status then
		return { added = status.added, modified = status.changed, removed = status.removed }
	end
end

return M
