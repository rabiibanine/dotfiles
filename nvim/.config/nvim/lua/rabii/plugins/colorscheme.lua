-- Colorschemes. Which one is active is decided by config/theme.lua, from the
-- desktop's current scheme (docs/decisions/0016) -- not here. All lazy:
-- lazy.nvim loads a colorscheme plugin automatically on `:colorscheme <name>`.
return {
	{
		"catppuccin/nvim",
		name = "catppuccin",
		lazy = true,
		opts = {
			flavour = "mocha",
			transparent_background = true,
			float = { transparent = true },
		},
	},
	{
		"ellisonleao/gruvbox.nvim",
		lazy = true,
		opts = { transparent_mode = true },
	},
	{
		-- Fallback for palettes with no native Neovim theme: base16 colors
		-- rendered by Noctalia (noctalia/.config/noctalia/templates/nvim-base16.lua).
		"nvim-mini/mini.base16",
		lazy = true,
	},
}
