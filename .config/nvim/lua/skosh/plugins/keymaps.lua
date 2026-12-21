local function set_words_keys(buf)
	if #vim.lsp.get_clients({ bufnr = buf, method = "textDocument/documentHighlight" }) == 0 then
		return
	end
	vim.keymap.set("n", "]]", function()
		Snacks.words.jump(vim.v.count1)
	end, { buffer = buf, desc = "Next reference" })
	vim.keymap.set("n", "[[", function()
		Snacks.words.jump(-vim.v.count1)
	end, { buffer = buf, desc = "Previous reference" })
end

local words_group = vim.api.nvim_create_augroup("skosh_snacks_words_keys", { clear = true })

vim.api.nvim_create_autocmd("LspAttach", {
	group = words_group,
	callback = function(args)
		set_words_keys(args.buf)
	end,
})

vim.api.nvim_create_autocmd("FileType", {
	group = words_group,
	callback = function(args)
		vim.schedule(function()
			if vim.api.nvim_buf_is_valid(args.buf) then
				set_words_keys(args.buf)
			end
		end)
	end,
})

local function builtin(picker)
	return function()
		require("telescope.builtin")[picker]()
	end
end

local function show_source_definitions(result, client)
	if not result or vim.tbl_isempty(result) then
		vim.notify("No source definition found", vim.log.levels.WARN)
	elseif #result == 1 then
		vim.lsp.util.show_document(result[1], client.offset_encoding, { focus = true })
	else
		vim.fn.setqflist({}, " ", {
			title = "Source definitions",
			items = vim.lsp.util.locations_to_items(result, client.offset_encoding),
		})
		require("telescope.builtin").quickfix()
	end
end

local function source_definition_or_implementation()
	local client = vim.lsp.get_clients({ bufnr = 0, name = "vtsls" })[1]
	if not client then
		return require("telescope.builtin").lsp_implementations()
	end
	local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
	client:exec_cmd({
		title = "Go to source definition",
		command = "typescript.goToSourceDefinition",
		arguments = { params.textDocument.uri, params.position },
	}, { bufnr = 0 }, function(err, result)
		if err then
			vim.notify(err.message, vim.log.levels.ERROR)
			return
		end
		show_source_definitions(result, client)
	end)
end

local function open_line_commit()
	local file = vim.api.nvim_buf_get_name(0)
	if file == "" or vim.bo.buftype ~= "" then
		vim.notify("Not a file", vim.log.levels.WARN)
		return
	end
	local buf = vim.api.nvim_get_current_buf()
	local line = vim.api.nvim_win_get_cursor(0)[1]
	local buffer = table.concat(vim.api.nvim_buf_get_lines(buf, 0, -1, false), "\n") .. "\n"
	vim.system(
		{ "git", "blame", "--porcelain", "-L", line .. "," .. line, "--contents", "-", "--", file },
		{ cwd = vim.fs.dirname(file), stdin = buffer, text = true },
		vim.schedule_wrap(function(result)
			if vim.api.nvim_get_current_buf() ~= buf then
				return
			end
			if result.code ~= 0 then
				vim.notify(vim.trim(result.stderr), vim.log.levels.WARN)
				return
			end
			local sha, orig_line = result.stdout:match("^(%x+) (%d+)")
			local path = result.stdout:match("\nfilename ([^\n]+)")
			if not sha or not path then
				vim.notify("Could not read git blame", vim.log.levels.WARN)
				return
			end
			if sha:match("^0+$") then
				vim.notify("Line is not committed yet", vim.log.levels.WARN)
				return
			end
			require("gitsigns").show(sha .. ":" .. path, { open = "tabnew" }, function(err)
				if err then
					vim.notify(err, vim.log.levels.ERROR)
					return
				end
				vim.schedule(function()
					pcall(vim.api.nvim_win_set_cursor, 0, { tonumber(orig_line), 0 })
				end)
			end)
		end)
	)
end

local function stage_or_unstage_buffer()
	local gitsigns = require("gitsigns")
	if #(gitsigns.get_hunks() or {}) > 0 then
		gitsigns.stage_buffer()
	else
		gitsigns.reset_buffer_index()
	end
end

local function toggle_diff_overlay()
	-- mini.diff attaches only to listed files in a git repo, and errors in any other buffer.
	if not MiniDiff.get_buf_data() then
		local path = vim.uv.fs_realpath(vim.api.nvim_buf_get_name(0))
		if vim.bo.buftype ~= "" or not path or vim.fn.isdirectory(path) == 1 then
			vim.notify("Not a file", vim.log.levels.WARN)
			return
		end
		if not vim.fs.root(path, ".git") then
			vim.notify("Not in a git repository", vim.log.levels.WARN)
			return
		end
		MiniDiff.enable(0)
	end
	MiniDiff.toggle_overlay(0)
end

local function goto_hunk(direction)
	local diff_key = direction == "next" and "]c" or "[c"
	return function()
		if vim.wo.diff or not MiniDiff.get_buf_data() then
			vim.cmd.normal({ vim.v.count1 .. diff_key, bang = true })
		else
			MiniDiff.goto_hunk(direction)
		end
	end
end

local function select_textobject(query)
	return function()
		require("nvim-treesitter-textobjects.select").select_textobject(query, "textobjects")
	end
end

local function goto_function_start(method)
	return function()
		require("nvim-treesitter-textobjects.move")[method]("@function.outer", "textobjects")
	end
end

return {
	{
		"nvim-telescope/telescope.nvim",
		keys = {
			{ ";f", builtin("find_files"), desc = "Find files" },
			{ ";g", builtin("live_grep"), desc = "Live grep" },
			{ ";;", builtin("resume"), desc = "Resume last picker" },
			{ "\\\\", builtin("buffers"), desc = "Buffers" },
			{ ";d", builtin("diagnostics"), desc = "Diagnostics" },
			{ "gd", builtin("lsp_definitions"), desc = "Go to definition" },
			{ "gy", builtin("lsp_type_definitions"), desc = "Go to type definition" },
			{ "gr", builtin("lsp_references"), desc = "References" },
			{ "gI", source_definition_or_implementation, desc = "Go to source definition / implementation" },
			{ ";c", builtin("lsp_incoming_calls"), desc = "Incoming calls" },
		},
		opts = {
			defaults = {
				mappings = {
					i = {
						["<C-j>"] = "move_selection_next",
						["<C-k>"] = "move_selection_previous",
						["<Esc>"] = "close",
						["<C-s>"] = "select_horizontal",
						["<C-x>"] = false,
					},
				},
			},
		},
	},
	{
		"nvim-neo-tree/neo-tree.nvim",
		keys = {
			{ "sf", "<Cmd>Neotree toggle reveal<CR>", desc = "Toggle explorer" },
		},
		opts = {
			window = {
				mappings = {
					h = "close_node",
					l = {
						function(state)
							local node = state.tree:get_node()
							if not node or (node.type == "directory" and node:is_expanded()) then
								return
							end
							state.commands.open(state)
						end,
						desc = "open",
					},
					q = "close_window",
					s = "none",
					S = "open_split",
					v = "open_vsplit",
					t = "open_tabnew",
				},
			},
		},
	},
	{
		"nvim-treesitter/nvim-treesitter-textobjects",
		keys = {
			{ "af", select_textobject("@function.outer"), mode = { "x", "o" }, desc = "Around function" },
			{ "if", select_textobject("@function.inner"), mode = { "x", "o" }, desc = "Inside function" },
			{ "ac", select_textobject("@class.outer"), mode = { "x", "o" }, desc = "Around class" },
			{ "ic", select_textobject("@class.inner"), mode = { "x", "o" }, desc = "Inside class" },
			{ "aa", select_textobject("@parameter.outer"), mode = { "x", "o" }, desc = "Around argument" },
			{ "ia", select_textobject("@parameter.inner"), mode = { "x", "o" }, desc = "Inside argument" },
			{ "]f", goto_function_start("goto_next_start"), mode = { "n", "x", "o" }, desc = "Next function start" },
			{
				"[f",
				goto_function_start("goto_previous_start"),
				mode = { "n", "x", "o" },
				desc = "Previous function start",
			},
		},
	},
	{
		"folke/snacks.nvim",
		keys = {
			{
				";n",
				function()
					Snacks.notifier.show_history()
				end,
				desc = "Notification history",
			},
			{
				"<leader>cR",
				function()
					Snacks.rename.rename_file()
				end,
				desc = "Rename file",
			},
			{
				"sg",
				function()
					vim.g.skosh_lazygit_win = vim.api.nvim_get_current_win()
					Snacks.lazygit()
				end,
				desc = "Lazygit",
			},
		},
	},
	{
		"stevearc/conform.nvim",
		keys = {
			{
				"<leader>f",
				function()
					require("conform").format()
				end,
				desc = "Format",
			},
		},
	},
	{
		"lewis6991/gitsigns.nvim",
		keys = {
			{ "<leader>gb", "<Cmd>Gitsigns blame_line<CR>", desc = "Blame line" },
			{ "<leader>gB", "<Cmd>Gitsigns blame<CR>", desc = "Blame buffer" },
			{ "<leader>go", open_line_commit, desc = "Open file at line's last commit" },
			{ "<leader>gs", stage_or_unstage_buffer, desc = "Stage / unstage buffer" },
			{ "<leader>gh", "<Cmd>Gitsigns stage_hunk<CR>", desc = "Stage / unstage hunk" },
			{
				";h",
				function()
					require("gitsigns").setqflist("all", { open = false }, function()
						vim.schedule(builtin("quickfix"))
					end)
				end,
				desc = "Git hunks",
			},
		},
	},
	{
		"craftzdog/mini.diff",
		keys = {
			{
				"<leader>gd",
				toggle_diff_overlay,
				desc = "Toggle diff overlay",
			},
			{ "]c", goto_hunk("next"), desc = "Next hunk" },
			{ "[c", goto_hunk("prev"), desc = "Previous hunk" },
		},
		opts = {
			mappings = {
				apply = "",
				reset = "",
				textobject = "",
				goto_first = "",
				goto_prev = "",
				goto_next = "",
				goto_last = "",
			},
		},
	},
	{
		"esmuellert/codediff.nvim",
		keys = {
			{
				"<leader>dv",
				function()
					if require("codediff").get_session() then
						require("codediff.ui.lifecycle").close()
					else
						vim.cmd.CodeDiff()
					end
				end,
				desc = "Toggle diff view",
			},
			{ "<leader>dh", "<Cmd>CodeDiff history %<CR>", desc = "File history" },
			{ "<leader>dH", "<Cmd>CodeDiff history<CR>", desc = "Repo history" },
		},
	},
	{
		"folke/todo-comments.nvim",
		optional = true,
		keys = {
			{ ";t", "<Cmd>TodoTelescope<CR>", desc = "TODO comments" },
		},
	},
	{
		"saghen/blink.cmp",
		opts = {
			keymap = {
				preset = "enter",
				["<C-j>"] = { "select_next", "fallback" },
				["<C-k>"] = { "select_prev", "fallback" },
			},
			cmdline = {
				keymap = {
					["<C-j>"] = { "select_next", "fallback" },
					["<C-k>"] = { "select_prev", "fallback" },
				},
			},
		},
	},
}
