local M = {}

local LEFT_SEP = ""
local RIGHT_SEP = ""
local PADDING = "   "
local MAX_NAME = 20
local CUT_NAME = 17

function M.set_highlights()
	local c = require("catppuccin.palettes").get_palette()
	local set = vim.api.nvim_set_hl
	set(0, "SkoshTabActive", { fg = c.base, bg = c.yellow, bold = true })
	set(0, "SkoshTabActiveSep", { fg = c.yellow })
	set(0, "SkoshTabInactive", { fg = c.text, bg = c.surface0 })
	set(0, "SkoshTabInactiveSep", { fg = c.surface0 })
	set(0, "TabLineFill", {})
end

local function shorten(name)
	if vim.fn.strchars(name) > MAX_NAME then
		return vim.fn.strcharpart(name, 0, CUT_NAME) .. "…"
	end
	return name
end

local function label(buf)
	if vim.bo[buf].filetype == "neo-tree" then
		return "[Explorer]"
	end
	if vim.bo[buf].buftype == "terminal" then
		return "[Terminal]"
	end
	local path = vim.api.nvim_buf_get_name(buf)
	if path == "" then
		return "[No Name]"
	end
	local name = vim.fs.basename(path)
	local icon = require("mini.icons").get("file", name)
	return icon .. " " .. shorten(name)
end

local function tab(tabpage, current)
	local buf = vim.api.nvim_win_get_buf(vim.api.nvim_tabpage_get_win(tabpage))
	local hl = current and "SkoshTabActive" or "SkoshTabInactive"
	local text = label(buf)
	if vim.bo[buf].modified then
		text = "[+] " .. text
	end
	return table.concat({
		"%#" .. hl .. "Sep#" .. LEFT_SEP,
		"%#" .. hl .. "#" .. PADDING .. (text:gsub("%%", "%%%%")) .. PADDING,
		"%#" .. hl .. "Sep#" .. RIGHT_SEP,
	})
end

function M.render()
	local current = vim.api.nvim_get_current_tabpage()
	local parts = {}
	for _, tabpage in ipairs(vim.api.nvim_list_tabpages()) do
		parts[#parts + 1] = tab(tabpage, tabpage == current)
	end
	return table.concat(parts) .. "%#TabLineFill#"
end

return M
