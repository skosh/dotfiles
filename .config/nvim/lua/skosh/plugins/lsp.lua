local servers = {
	"vtsls",
	"eslint",
	"basedpyright",
	"ruff",
	"ruby_lsp",
	"lua_ls",
	"cssls",
	"tailwindcss",
}

local formatters = {
	"prettierd",
	"prettier",
	"stylua",
	"shfmt",
}

return {
	{
		"neovim/nvim-lspconfig",
		event = { "BufReadPre", "BufNewFile" },
		dependencies = { "saghen/blink.cmp" },
		config = function()
			vim.lsp.config("*", {
				capabilities = {
					workspace = {
						fileOperations = {
							didRename = true,
							willRename = true,
						},
					},
				},
			})
			vim.lsp.enable("rust_analyzer")
		end,
	},
	{
		"folke/lazydev.nvim",
		ft = "lua",
		opts = {
			library = {
				{ path = "${3rd}/luv/library", words = { "vim%.uv" } },
				{ path = "snacks.nvim", words = { "Snacks" } },
			},
		},
	},
	{
		"mason-org/mason.nvim",
		cmd = "Mason",
		opts = {},
	},
	{
		"mason-org/mason-lspconfig.nvim",
		event = { "BufReadPre", "BufNewFile" },
		dependencies = {
			"mason-org/mason.nvim",
			"neovim/nvim-lspconfig",
		},
		opts = {
			ensure_installed = servers,
			automatic_enable = servers,
		},
	},
	{
		"WhoIsSethDaniel/mason-tool-installer.nvim",
		event = "VeryLazy",
		dependencies = { "mason-org/mason.nvim" },
		opts = {
			ensure_installed = formatters,
			auto_update = false,
			run_on_start = true,
		},
		config = function(_, opts)
			require("mason-tool-installer").setup(opts)
			-- The plugin installs on VimEnter, which has already fired by VeryLazy.
			require("mason-tool-installer").run_on_start()
		end,
	},
}
