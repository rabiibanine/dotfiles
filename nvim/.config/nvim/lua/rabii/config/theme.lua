-- Follows the desktop colorscheme (docs/decisions/0016).
--
-- bin/.local/bin/theme writes ~/.local/state/dotfiles/theme.env whenever
-- Noctalia's palette changes:
--   NVIM_COLORSCHEME=gruvbox   -> :colorscheme gruvbox
--   NVIM_COLORSCHEME=          -> base16 from nvim-palette.lua (rendered by Noctalia)
--   (no file, e.g. WSL)        -> catppuccin-mocha
-- The directory is watched, so every running Neovim switches live.
local M = {}

local uv = vim.uv or vim.loop
local state_dir = (vim.env.XDG_STATE_HOME or (vim.env.HOME .. "/.local/state")) .. "/dotfiles"
local state_file = state_dir .. "/theme.env"
local palette_file = state_dir .. "/nvim-palette.lua"
local DEFAULT = "catppuccin-mocha"

local function read_state()
	local state = {}
	local f = io.open(state_file, "r")
	if not f then
		return nil
	end
	for line in f:lines() do
		local key, value = line:match("^([%w_]+)=(.*)$")
		if key then
			state[key] = value
		end
	end
	f:close()
	return state
end

-- base16 themes paint a background; clear it so the terminal's transparency
-- shows through like with the other (transparent) colorschemes.
local function clear_backgrounds()
	for _, group in ipairs({ "Normal", "NormalNC", "SignColumn", "EndOfBuffer", "LineNr" }) do
		local hl = vim.api.nvim_get_hl(0, { name = group, link = false })
		hl.bg = nil
		vim.api.nvim_set_hl(0, group, hl)
	end
end

local function apply_base16()
	local ok, palette = pcall(dofile, palette_file)
	if not ok or type(palette) ~= "table" then
		return false
	end
	vim.cmd("highlight clear")
	require("mini.base16").setup({ palette = palette })
	vim.g.colors_name = "noctalia-base16"
	clear_backgrounds()
	return true
end

-- What the last apply() used (theme.env + palette mtime), so the focus
-- re-check below only does work when something actually changed.
local applied_sig

local function signature()
	local st_env, st_pal = uv.fs_stat(state_file), uv.fs_stat(palette_file)
	return (st_env and st_env.mtime.sec .. "." .. st_env.mtime.nsec or "-")
		.. "/"
		.. (st_pal and st_pal.mtime.sec .. "." .. st_pal.mtime.nsec or "-")
end

--- Apply the scheme from the state file. `notify` = say so (live switches).
function M.apply(notify)
	applied_sig = signature()
	local state = read_state()
	local wanted = state and state.NVIM_COLORSCHEME or DEFAULT
	local applied
	if wanted ~= "" and pcall(vim.cmd.colorscheme, wanted) then
		applied = wanted
	elseif wanted == "" and apply_base16() then
		applied = "base16 (" .. (state.NOCTALIA_PALETTE or "?") .. ")"
	else
		pcall(vim.cmd.colorscheme, DEFAULT)
		applied = DEFAULT .. " (fallback)"
	end
	if notify then
		vim.notify("Colorscheme: " .. applied, vim.log.levels.INFO, { title = "theme" })
	end
end

-- Watch the directory (the file itself is replaced atomically, which would
-- end a watch on the file). Debounced: one switch per burst of writes.
local function watch()
	vim.fn.mkdir(state_dir, "p")
	local handle = uv.new_fs_event()
	if not handle then
		return
	end
	local timer = uv.new_timer()
	handle:start(state_dir, {}, function(err, filename)
		if err or not (filename == "theme.env" or filename == "nvim-palette.lua") then
			return
		end
		timer:stop()
		timer:start(150, 0, vim.schedule_wrap(function()
			M.apply(true)
		end))
	end)
end

function M.setup()
	M.apply(false)
	watch()
	-- Safety net: if the watcher missed a switch (inotify limit, state dir
	-- recreated, ...), catch up when Neovim regains focus or resumes (Ctrl-Z).
	vim.api.nvim_create_autocmd({ "FocusGained", "VimResume" }, {
		group = vim.api.nvim_create_augroup("rabii_theme", { clear = true }),
		-- nested: lazy.nvim loads colorscheme plugins from a ColorSchemePre
		-- autocmd, and lualine re-themes on ColorScheme; without nesting
		-- neither fires from inside this autocmd.
		nested = true,
		callback = function()
			if signature() ~= applied_sig then
				M.apply(true)
			end
		end,
	})
end

return M
