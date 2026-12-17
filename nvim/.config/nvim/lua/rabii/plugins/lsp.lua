return {
	{
		-- The ONLY mason spec: other files list it as a dependency by this same
		-- name. Loaded on demand by mason-lspconfig / conform / :Mason.
		"mason-org/mason.nvim",
		cmd = "Mason",
		opts = {
			ui = {
				border = "rounded",
				backdrop = 100,
			},
		},
	},
	{
		"mason-org/mason-lspconfig.nvim",
		event = { "BufReadPre", "BufNewFile" },
		dependencies = {
			"mason-org/mason.nvim",
			"neovim/nvim-lspconfig",
			"saghen/blink.cmp",
			"saghen/blink.lib",
		},
		opts = {
			ensure_installed = {
				"lua_ls", -- editing this config itself
				"basedpyright", -- python
				"ruff", -- python (linting + formatting, via its native LSP mode)
				"vtsls", -- typescript/javascript
				"html",
				"cssls",
				"jsonls",
				"eslint",
				"clangd", -- c and c++
				"marksman",
				"jdtls",
				"lemminx",
			},
			automatic_enable = { exclude = { "jdtls" } },
		},
		config = function(_, opts)
			vim.lsp.config("*", {
				capabilities = require("blink.cmp").get_lsp_capabilities(),
			})

			vim.lsp.config("lua_ls", {
				settings = {
					Lua = {
						diagnostics = { globals = { "vim" } },
						workspace = { checkThirdParty = false },
					},
				},
			})

			-- ruff handles linting; basedpyright handles types/hover/go-to-def.
			-- Running both is the standard pairing — disable ruff's hover so it
			-- doesn't fight basedpyright's.
			vim.lsp.config("ruff", {
				on_attach = function(client)
					client.server_capabilities.hoverProvider = false
				end,
			})

			vim.lsp.config("basedpyright", {
				settings = {
					basedpyright = {
						analysis = {
							typeCheckingMode = "standard",
						},
					},
				},
			})

			require("mason-lspconfig").setup(opts)

			vim.api.nvim_create_autocmd("LspAttach", {
				group = vim.api.nvim_create_augroup("rabii_lsp_attach", { clear = true }),
				callback = function(event)
					local map = function(mode, lhs, rhs, desc)
						vim.keymap.set(mode, lhs, rhs, { buffer = event.buf, desc = desc })
					end
					-- gd/gD/gr/gI/gy are snacks pickers (plugins/snacks.lua) -- don't
					-- redefine them here, buffer-local maps would shadow those.
					map("n", "K", vim.lsp.buf.hover, "Hover documentation")
					map("n", "<leader>rn", vim.lsp.buf.rename, "Rename symbol")
					map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code action")
					map("n", "[d", function()
						vim.diagnostic.jump({ count = -1, float = true })
					end, "Previous diagnostic")
					map("n", "]d", function()
						vim.diagnostic.jump({ count = 1, float = true })
					end, "Next diagnostic")
				end,
			})

			vim.diagnostic.config({
				virtual_text = true,
				signs = true,
				underline = true,
				severity_sort = true,
			})
		end,
	},
}
