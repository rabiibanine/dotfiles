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
	-- One per wallpapers/<scheme>/scheme.conf NVIM_COLORSCHEME. All transparent
	-- so kitty's background (and blur) shows through, like catppuccin.
	{
		"folke/tokyonight.nvim",
		lazy = true,
		opts = { style = "night", transparent = true },
	},
	{
		"rebelot/kanagawa.nvim",
		lazy = true,
		opts = { transparent = true },
	},
	{
		"rose-pine/neovim",
		name = "rose-pine",
		lazy = true,
		opts = { variant = "main", styles = { transparency = true } },
	},
	{
		"gbprod/nord.nvim",
		lazy = true,
		opts = { transparent = true },
	},
	{
		"Mofiqul/dracula.nvim",
		lazy = true,
		opts = { transparent_bg = true },
	},
	{
		"Shatur/neovim-ayu",
		main = "ayu",
		lazy = true,
		opts = { mirage = false, overrides = { Normal = { bg = "None" }, NormalNC = { bg = "None" } } },
	},
	{
		"eldritch-theme/eldritch.nvim",
		lazy = true,
		opts = { transparent = true },
	},
	{
		-- Fallback for palettes with no native Neovim theme: base16 colors
		-- rendered by Noctalia (noctalia/.config/noctalia/templates/nvim-base16.lua).
		"nvim-mini/mini.base16",
		lazy = true,
	},
}
