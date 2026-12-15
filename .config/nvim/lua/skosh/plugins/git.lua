return {
	{
		"lewis6991/gitsigns.nvim",
		event = { "BufReadPre", "BufNewFile" },
		opts = {},
	},
	{
		"craftzdog/mini.diff",
		branch = "feat/grouping",
		event = { "BufReadPre", "BufNewFile" },
		opts = {
			view = {
				style = "sign",
				signs = { add = "", change = "", delete = "" },
				overlay_style = "hunk",
			},
		},
	},
	{
		"esmuellert/codediff.nvim",
		cmd = "CodeDiff",
		opts = {
			diff = {
				compact = true,
				compact_context_lines = 8,
			},
			explorer = {
				view_mode = "tree",
				width = 50,
				auto_open_on_cursor = true,
				line_stats = { enabled = true },
			},
		},
	},
	{
		"linrongbin16/gitlinker.nvim",
		cmd = "GitLink",
		opts = {},
	},
}
