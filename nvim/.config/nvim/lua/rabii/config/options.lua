local opt = vim.opt

-- Disable netrw: neo-tree (plugins/neo-tree.lua) handles directories instead.
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- Disable unused providers
vim.g.loaded_python3_provider = 0
vim.g.loaded_node_provider = 0
vim.g.loaded_ruby_provider = 0
vim.g.loaded_perl_provider = 0

-- UI
opt.number = true
opt.relativenumber = true
opt.cursorline = true
opt.signcolumn = "yes"
opt.termguicolors = true
opt.scrolloff = 8
opt.wrap = false
opt.splitright = true
opt.splitbelow = true

-- Indentation
opt.tabstop = 2
opt.softtabstop = 2
opt.shiftwidth = 2
opt.expandtab = true
opt.autoindent = true
opt.smartindent = true

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.incsearch = true
opt.hlsearch = true

-- Files / undo
opt.swapfile = false
opt.backup = false
opt.undofile = true
opt.undodir = vim.fn.stdpath("state") .. "/undo"

-- Behavior
opt.mouse = "a"
opt.updatetime = 250
opt.timeoutlen = 300 -- keep this snappy so jk/kj don't feel delayed
opt.completeopt = { "menu", "menuone", "noselect" }
opt.confirm = true

-- Whitespace characters
opt.list = true
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }

-- Remove ~ characters
opt.fillchars = { eob = " " }

-- WSL Clipboard

if vim.fn.has("wsl") == 1 then
	local paste = {
		"powershell.exe",
		"-NoProfile",
		"-Command",
		"[Console]::Out.Write((Get-Clipboard -Raw).Replace([string][char]13, [string]::Empty))",
	}
	vim.g.clipboard = {
		name = "WslClipboard",
		copy = {
			["+"] = "clip.exe",
			["*"] = "clip.exe",
		},
		paste = {
			["+"] = paste,
			["*"] = paste,
		},
		cache_enabled = 0,
	}
end
