return {
	"stevearc/conform.nvim",
	event = { "BufReadPre", "BufNewFile" },
	config = function()
		local conform = require("conform")

		conform.setup({
			formatters_by_ft = {
				javascript = { "oxfmt" },
				typescript = { "oxfmt" },
				javascriptreact = { "oxfmt" },
				typescriptreact = { "oxfmt" },
				html = { "prettier" },
				json = { "oxfmt" },
				yaml = { "prettier" },
				markdown = { "prettier" },
				graphql = { "prettier" },
				lua = { "stylua" },
				python = { "isort", "black" },
				sql = { "sql_formatter" },
			},
			formatters = {
				prettier = {
					command = vim.fn.stdpath("data") .. "/mason/bin/prettier",
				},
				sql_formatter = {
					args = { "--config", '{"keywordCase": "upper", "tabWidth": 2}' },
				},
				-- oxfmt has no stdin support; it formats files in-place.
				-- Override conform's default (--stdin-filepath) to tempfile mode.
				oxfmt = {
					args = { "$FILENAME" },
					stdin = false,
				},
			},
			format_on_save = {
				lsp_fallback = true,
				async = false,
				timeout_ms = 2500,
			},
		})

		vim.keymap.set({ "n", "v" }, "<leader>mp", function()
			conform.format({
				lsp_fallback = true,
				async = false,
				timeout_ms = 2500,
			})
		end, { desc = "Format file or range (in visual mode)" })
	end,
}
