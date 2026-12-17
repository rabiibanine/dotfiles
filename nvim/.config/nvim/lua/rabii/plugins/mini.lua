return {
	{
		"nvim-mini/mini.ai",
		event = "VeryLazy",
		opts = {}, -- better a/i textobjects: af/if (function), ac/ic (class), etc.
	},
	{
		"nvim-mini/mini.surround",
		event = "VeryLazy",
		opts = {}, -- sa = add, sd = delete, sr = replace, sf/sF = find, sh = highlight
	},
	{
		"nvim-mini/mini.pairs",
		event = "VeryLazy",
		opts = {}, -- auto-closes (), [], {}, "", ''
	},
	{
		"nvim-mini/mini.diff",
		event = "VeryLazy",
		opts = { view = { style = "sign", signs = { add = "", change = "", delete = "" } } },
	},
	{
		"nvim-mini/mini.hipatterns",
		event = "VeryLazy",
		-- highlights #rrggbb colors in their own color, and TODO/FIXME/HACK/NOTE
		opts = function()
			local hi = require("mini.hipatterns")
			return {
				highlighters = {
					fixme = { pattern = "%f[%w]()FIXME()%f[%W]", group = "MiniHipatternsFixme" },
					hack = { pattern = "%f[%w]()HACK()%f[%W]", group = "MiniHipatternsHack" },
					todo = { pattern = "%f[%w]()TODO()%f[%W]", group = "MiniHipatternsTodo" },
					note = { pattern = "%f[%w]()NOTE()%f[%W]", group = "MiniHipatternsNote" },
					hex_color = hi.gen_highlighter.hex_color(),
				},
			}
		end,
	},
}
