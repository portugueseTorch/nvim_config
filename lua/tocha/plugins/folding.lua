return {
	"kevinhwang91/nvim-ufo",
	dependencies = { "kevinhwang91/promise-async" },
	event = "BufReadPost",
	init = function()
		-- These options must be set before the plugin loads.
		-- ufo expects a large foldlevel so the buffer opens unfolded by default;
		-- you fold explicitly with zc/zM.
		vim.o.foldlevel = 99
		vim.o.foldlevelstart = 99
		vim.o.foldenable = true
	end,
	config = function()
		local ufo = require("ufo")

		ufo.setup({
			provider_selector = function(_, _, _)
				return { "treesitter", "indent" }
			end,
		})

		local map = vim.keymap.set
		map("n", "<leader>co", "za", { desc = "Toggle fold under cursor", remap = true })
		map("n", "zR", ufo.openAllFolds, { desc = "Open all folds" })
		map("n", "zM", ufo.closeAllFolds, { desc = "Close all folds" })
		map("n", "zr", ufo.openFoldsExceptKinds, { desc = "Open folds except kinds" })
		map("n", "zm", ufo.closeFoldsWith, { desc = "Close folds with level" })
		map("n", "zp", function()
			ufo.peekFoldedLinesUnderCursor()
		end, { desc = "Peek folded lines" })
	end,
}
