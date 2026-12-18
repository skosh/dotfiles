local map = vim.keymap.set

map("n", "ZR", "<Cmd>wall | restart<CR>", { desc = "Save all and restart" })

map("n", "x", '"_x', { desc = "Delete char without yanking" })
map("x", "<leader>d", '"_d', { desc = "Delete without yanking" })
map("x", "<leader>c", '"_c', { desc = "Change without yanking" })
map("x", "<leader>p", "P", { desc = "Paste without yanking" })

map("n", "+", "<C-a>", { desc = "Increment number" })
map("n", "-", "<C-x>", { desc = "Decrement number" })

map("n", "<C-a>", "gg<S-v>G", { desc = "Select all" })

map("n", "te", "<Cmd>tabedit<CR>", { desc = "New tab" })
map("n", "tx", "<Cmd>tabclose<CR>", { desc = "Close tab" })
map("n", "<Tab>", "<Cmd>tabnext<CR>", { desc = "Next tab" })
map("n", "<S-Tab>", "<Cmd>tabprevious<CR>", { desc = "Previous tab" })

map("n", "ss", "<Cmd>split<CR>", { desc = "Split below" })
map("n", "sv", "<Cmd>vsplit<CR>", { desc = "Split right" })
map("n", "sh", "<C-w>h", { desc = "Window left" })
map("n", "sj", "<C-w>j", { desc = "Window down" })
map("n", "sk", "<C-w>k", { desc = "Window up" })
map("n", "sl", "<C-w>l", { desc = "Window right" })

map("n", "<C-m>", "<C-i>", { desc = "Jump forward" })

local function open_line_without_comment(key)
	return function()
		local formatoptions = vim.bo.formatoptions
		vim.bo.formatoptions = formatoptions:gsub("o", "")
		vim.api.nvim_create_autocmd("InsertEnter", {
			buffer = 0,
			once = true,
			callback = function()
				vim.bo.formatoptions = formatoptions
			end,
		})
		return key
	end
end
map("n", "<leader>o", open_line_without_comment("o"), { expr = true, desc = "Open line below without comment" })
map("n", "<leader>O", open_line_without_comment("O"), { expr = true, desc = "Open line above without comment" })

map("n", "<leader>h", "<Cmd>nohlsearch<CR>", { desc = "Clear search highlight" })
map("n", "gl", vim.diagnostic.open_float, { desc = "Line diagnostics" })

for _, lhs in ipairs({ "grr", "gra", "grn", "gri", "grt", "grx" }) do
	pcall(vim.keymap.del, "n", lhs)
end
pcall(vim.keymap.del, "x", "gra")

map("n", "gD", vim.lsp.buf.declaration, { desc = "Go to declaration" })
map("n", "gK", vim.lsp.buf.signature_help, { desc = "Signature help" })
map("i", "<C-k>", vim.lsp.buf.signature_help, { desc = "Signature help" })
map("n", "<C-j>", function()
	vim.diagnostic.jump({ count = 1, float = true })
end, { desc = "Next diagnostic" })
map("n", "<leader>ca", vim.lsp.buf.code_action, { desc = "Code actions" })
map("n", "<leader>cr", vim.lsp.buf.rename, { desc = "Rename symbol" })
map("n", "<leader>cl", "<Cmd>checkhealth vim.lsp<CR>", { desc = "LSP info" })

local function close_hidden_buffers()
	local visible = {}
	for _, win in ipairs(vim.api.nvim_list_wins()) do
		visible[vim.api.nvim_win_get_buf(win)] = true
	end
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		local bo = vim.bo[buf]
		if bo.buflisted and not visible[buf] and not bo.modified and bo.buftype ~= "terminal" then
			vim.api.nvim_buf_delete(buf, {})
		end
	end
end
map("n", "<leader>bd", close_hidden_buffers, { desc = "Close hidden buffers" })
map("n", "<leader>uw", function()
	vim.wo.wrap = not vim.wo.wrap
end, { desc = "Toggle wrap" })
