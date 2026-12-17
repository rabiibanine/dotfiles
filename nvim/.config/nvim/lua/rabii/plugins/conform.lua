return {
	"stevearc/conform.nvim",
	event = { "BufWritePre" },
	cmd = { "ConformInfo" },
	dependencies = { "mason-org/mason.nvim", "WhoIsSethDaniel/mason-tool-installer.nvim" },
	keys = {
		{
			"<leader>lf",
			function()
				require("conform").format({ async = true, lsp_format = "fallback" })
			end,
			desc = "Format buffer",
		},
	},
	opts = {
		formatters_by_ft = {
			lua = { "stylua" },
			python = { "ruff_fix", "ruff_format" }, -- fix lint issues, then format
			javascript = { "prettierd" },
			typescript = { "prettierd" },
			javascriptreact = { "prettierd" },
			typescriptreact = { "prettierd" },
			html = { "prettierd" },
			css = { "prettierd" },
			markdown = { "prettierd" },
			json = { "prettierd" },
			c = { "clang-format" },
			cpp = { "clang-format" },
			java = { lsp_format = "prefer" },
			xml = { lsp_format = "prefer" },
			sql = { "sql_formatter" },
		},
		formatters = {
			sql_formatter = { prepend_args = { "-l", "plsql" } },
		},
		format_on_save = { timeout_ms = 500, lsp_format = "fallback" },
	},
	config = function(_, opts)
		require("conform").setup(opts)
		-- installs the formatter binaries themselves (ruff is already pulled
		-- in as an LSP server via mason-lspconfig, no need to duplicate it here)
		require("mason-tool-installer").setup({
			ensure_installed = { "stylua", "prettierd", "clang-format", "sql-formatter" },
		})
		-- The plugin's own check runs on VimEnter, which already fired by the
		-- time conform lazy-loads -- run it by hand (quiet if all installed).
		require("mason-tool-installer").run_on_start()
	end,
}
