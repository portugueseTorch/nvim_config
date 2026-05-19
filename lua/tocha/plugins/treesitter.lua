local parsers = {
	"asm",
	"bash",
	"c",
	"csv",
	"dockerfile",
	"gitignore",
	"go",
	"graphql",
	"javascript",
	"json",
	"lua",
	"markdown",
	"markdown_inline",
	"prisma",
	"python",
	"regex",
	"rust",
	"sql",
	"tsx",
	"typescript",
	"vim",
	"vimdoc",
	"yaml",
}

return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	lazy = false,
	build = function()
		require("nvim-treesitter").install(parsers):wait(300000)
	end,
	config = function()
		local nts = require("nvim-treesitter")

		nts.setup({
			install_dir = vim.fn.stdpath("data") .. "/site",
		})

		local function start_treesitter(buf)
			if not vim.api.nvim_buf_is_valid(buf) then
				return
			end
			if not pcall(vim.treesitter.start, buf) then
				return
			end
			vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
		end

		vim.api.nvim_create_autocmd("FileType", {
			callback = function(ev)
				start_treesitter(ev.buf)
			end,
		})

		-- Incremental selection.
		-- <C-p>: start / expand selection to parent node.
		-- <BS>:  shrink selection back to previous node.
		local selection_stack = {}

		local function select_node(node)
			local srow, scol, erow, ecol = node:range()
			-- Convert end-exclusive to end-inclusive for visual selection.
			if ecol == 0 then
				erow = erow - 1
				local line = vim.api.nvim_buf_get_lines(0, erow, erow + 1, true)[1] or ""
				ecol = math.max(#line - 1, 0)
			else
				ecol = ecol - 1
			end
			vim.api.nvim_buf_set_mark(0, "<", srow + 1, scol, {})
			vim.api.nvim_buf_set_mark(0, ">", erow + 1, ecol, {})
			vim.cmd("normal! gv")
		end

		local function ranges_equal(a, b)
			return a[1] == b[1] and a[2] == b[2] and a[3] == b[3] and a[4] == b[4]
		end

		local function init_selection()
			local buf = vim.api.nvim_get_current_buf()
			local node = vim.treesitter.get_node()
			if not node then
				return
			end
			selection_stack[buf] = { node }
			select_node(node)
		end

		local function expand_selection()
			local buf = vim.api.nvim_get_current_buf()
			local stack = selection_stack[buf]
			if not stack or #stack == 0 then
				init_selection()
				return
			end
			local node = stack[#stack]
			local parent = node:parent()
			local node_range = { node:range() }
			while parent and ranges_equal({ parent:range() }, node_range) do
				parent = parent:parent()
			end
			if not parent then
				select_node(node)
				return
			end
			table.insert(stack, parent)
			select_node(parent)
		end

		local function shrink_selection()
			local buf = vim.api.nvim_get_current_buf()
			local stack = selection_stack[buf]
			if not stack or #stack <= 1 then
				return
			end
			table.remove(stack)
			select_node(stack[#stack])
		end

		vim.keymap.set("n", "<C-p>", init_selection, { desc = "Treesitter: init selection" })
		vim.keymap.set("x", "<C-p>", expand_selection, { desc = "Treesitter: expand selection" })
		vim.keymap.set("x", "<BS>", shrink_selection, { desc = "Treesitter: shrink selection" })

		vim.api.nvim_create_autocmd("BufWipeout", {
			callback = function(ev)
				selection_stack[ev.buf] = nil
			end,
		})
	end,
}
