local function update_imports_and_save(data)
	local modified = {}
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		modified[buf] = vim.bo[buf].modified
	end
	Snacks.rename.on_rename_file(data.source, data.destination)
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if vim.bo[buf].modified and not modified[buf] then
			vim.api.nvim_buf_call(buf, function()
				vim.cmd("silent write")
			end)
		end
	end
end

local function replace_directory_buffer()
	local buf = vim.api.nvim_get_current_buf()
	local name = vim.api.nvim_buf_get_name(buf)
	if name ~= "" and vim.fn.isdirectory(name) == 1 then
		vim.cmd.enew()
		vim.api.nvim_buf_delete(buf, { force = true })
	end
end

return {
	{
		"nvim-neo-tree/neo-tree.nvim",
		branch = "v3.x",
		lazy = false,
		dependencies = {
			"nvim-lua/plenary.nvim",
			"MunifTanjim/nui.nvim",
		},
		init = function()
			vim.g.loaded_netrw = 1
			vim.g.loaded_netrwPlugin = 1
			vim.api.nvim_create_autocmd("VimEnter", {
				group = vim.api.nvim_create_augroup("skosh_directory_argument", { clear = true }),
				callback = replace_directory_buffer,
			})
		end,
		opts = {
			close_if_last_window = true,
			enable_git_status = true,
			enable_diagnostics = true,
			window = {
				position = "left",
				width = 35,
			},
			filesystem = {
				hijack_netrw_behavior = "disabled",
				follow_current_file = { enabled = true },
				filtered_items = {
					hide_dotfiles = false,
					hide_gitignored = false,
				},
			},
			event_handlers = {
				{ event = "file_moved", handler = update_imports_and_save },
				{ event = "file_renamed", handler = update_imports_and_save },
			},
		},
	},
	{
		"nvim-telescope/telescope.nvim",
		cmd = "Telescope",
		dependencies = {
			"nvim-lua/plenary.nvim",
			{ "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
		},
		opts = {
			defaults = {
				layout_strategy = "horizontal",
				layout_config = { prompt_position = "top" },
				sorting_strategy = "ascending",
				borderchars = { "─", "│", "─", "│", "╭", "╮", "╯", "╰" },
			},
			pickers = {
				find_files = {
					find_command = { "fd", "--type", "f", "--hidden", "--exclude", ".git" },
				},
				live_grep = {
					additional_args = { "--hidden", "--glob", "!**/.git/*" },
				},
				buffers = {
					sort_mru = true,
				},
			},
		},
		config = function(_, opts)
			local telescope = require("telescope")
			telescope.setup(opts)
			telescope.load_extension("fzf")
		end,
	},
}
