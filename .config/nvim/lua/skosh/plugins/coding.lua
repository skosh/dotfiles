local prettier = { "prettierd", "prettier", stop_after_first = true }

return {
	{
		"saghen/blink.cmp",
		version = "1.*",
		event = { "InsertEnter", "CmdlineEnter" },
		dependencies = { "nvim-mini/mini.icons" },
		opts = {
			sources = {
				default = { "lsp", "path", "snippets", "buffer" },
			},
			completion = {
				accept = { auto_brackets = { enabled = true } },
				documentation = { auto_show = true, auto_show_delay_ms = 200 },
				ghost_text = { enabled = false },
				menu = {
					draw = {
						treesitter = { "lsp" },
						components = {
							kind_icon = {
								text = function(ctx)
									local icon = require("mini.icons").get("lsp", ctx.kind)
									return icon
								end,
								highlight = function(ctx)
									local _, hl = require("mini.icons").get("lsp", ctx.kind)
									return hl
								end,
							},
						},
					},
				},
			},
			cmdline = {
				completion = {
					menu = {
						auto_show = function()
							return vim.fn.getcmdtype() == ":"
						end,
					},
					list = { selection = { preselect = false } },
					ghost_text = { enabled = false },
				},
			},
		},
	},
	{
		"nvim-mini/mini.pairs",
		event = { "InsertEnter", "CmdlineEnter" },
		opts = {
			modes = { command = true },
		},
	},
	{
		"stevearc/conform.nvim",
		event = "BufWritePre",
		cmd = "ConformInfo",
		opts = {
			formatters_by_ft = {
				javascript = prettier,
				typescript = prettier,
				javascriptreact = prettier,
				typescriptreact = prettier,
				json = prettier,
				css = prettier,
				scss = prettier,
				less = prettier,
				html = prettier,
				markdown = prettier,
				mdx = prettier,
				yaml = prettier,
				python = { "ruff_organize_imports", "ruff_format" },
				ruby = { lsp_format = "prefer" },
				rust = { lsp_format = "prefer" },
				lua = { "stylua" },
				sh = { "shfmt" },
				zsh = { "shfmt" },
			},
			default_format_opts = { lsp_format = "fallback" },
			format_on_save = function(buf)
				if vim.b[buf].skosh_disable_autoformat then
					return
				end
				return { timeout_ms = 1000 }
			end,
		},
	},
}
