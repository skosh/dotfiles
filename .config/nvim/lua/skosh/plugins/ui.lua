return {
	{
		"catppuccin/nvim",
		name = "catppuccin",
		lazy = false,
		priority = 1100,
		opts = {
			flavour = "macchiato",
			transparent_background = true,
			auto_integrations = false,
			integrations = {
				gitsigns = true,
				mini = { enabled = true },
				neotree = true,
				snacks = { enabled = true },
				telescope = { enabled = true },
			},
		},
		config = function(_, opts)
			require("catppuccin").setup(opts)
			vim.cmd.colorscheme("catppuccin")
		end,
	},
	{
		"folke/snacks.nvim",
		lazy = false,
		priority = 1000,
		opts = {
			notifier = { enabled = true },
			indent = { enabled = true },
			statuscolumn = { enabled = true },
			words = { enabled = true },
			picker = { enabled = false },
			scroll = { enabled = false },
			lazygit = {
				theme = {
					activeBorderColor = { fg = "WarningMsg", bold = true },
				},
			},
		},
	},
	{
		"nvim-mini/mini.icons",
		lazy = true,
		opts = {},
		init = function()
			package.preload["nvim-web-devicons"] = function()
				require("mini.icons").mock_nvim_web_devicons()
				return package.loaded["nvim-web-devicons"]
			end
		end,
	},
	{
		"nvim-lualine/lualine.nvim",
		event = "VeryLazy",
		init = function()
			vim.api.nvim_create_autocmd("User", {
				group = vim.api.nvim_create_augroup("skosh_lualine_gitsigns", { clear = true }),
				pattern = "GitSignsUpdate",
				callback = function()
					if package.loaded.lualine then
						require("lualine").refresh({ place = { "statusline" } })
					end
				end,
			})
		end,
		opts = {
			options = {
				theme = "auto",
				globalstatus = true,
				refresh = {
					events = {
						"WinEnter",
						"BufEnter",
						"BufWritePost",
						"SessionLoadPost",
						"FileChangedShellPost",
						"VimResized",
						"Filetype",
						"CursorMoved",
						"CursorMovedI",
						"ModeChanged",
						"RecordingEnter",
						"RecordingLeave",
					},
				},
			},
			sections = {
				lualine_a = { "mode" },
				lualine_b = { "branch" },
				lualine_c = {
					Skosh.lualine.root_name,
					{ "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
					Skosh.lualine.pretty_path,
				},
				lualine_x = { Skosh.lualine.recording, "diagnostics", { "diff", source = Skosh.lualine.diff } },
				lualine_y = { "progress" },
				lualine_z = { "location" },
			},
		},
	},
	{
		"b0o/incline.nvim",
		event = "VeryLazy",
		opts = {
			hide = { cursorline = "focused_win" },
			render = function(props)
				local name = vim.fs.basename(vim.api.nvim_buf_get_name(props.buf))
				if name == "" then
					name = "[No Name]"
				end
				local icon, icon_hl = require("mini.icons").get("file", name)
				return {
					{ icon, group = icon_hl },
					" ",
					name,
					vim.bo[props.buf].modified and " [+]" or "",
				}
			end,
		},
	},
	{
		"rachartier/tiny-cmdline.nvim",
		lazy = false,
		opts = {
			position = { x = "50%", y = "20%" },
			on_reposition = function()
				require("tiny-cmdline").adapters.blink()
			end,
		},
	},
}
