return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	lazy = false, -- this plugin doesn't support lazy-loading
	build = ":TSUpdate",
	config = function()
		-- One parser per language there's an LSP/formatter for, plus the
		-- config formats this repo itself uses (kdl = niri, toml, yaml).
		-- Already-installed parsers are skipped, so this is cheap at startup.
		require("nvim-treesitter").install({
			"bash",
			"c",
			"cpp",
			"css",
			"diff",
			"gitcommit",
			"html",
			"java",
			"javascript",
			"json",
			"kdl",
			"lua",
			"markdown",
			"markdown_inline",
			"python",
			"query",
			"regex",
			"sql",
			"toml",
			"tsx",
			"typescript",
			"vim",
			"vimdoc",
			"xml",
			"yaml",
		})

		-- The main branch no longer auto-enables highlighting: start it for
		-- every buffer whose filetype has a parser. pcall = filetypes without
		-- one (neo-tree, dashboard, ...) are silently skipped.
		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("rabii_treesitter", { clear = true }),
			callback = function(args)
				pcall(vim.treesitter.start, args.buf)
			end,
		})
	end,
}
