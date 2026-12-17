-- Run by scripts/update.sh inside headless Neovim (with the real config):
--   nvim --headless -c "luafile scripts/update-nvim.lua" -c qa
-- Updates treesitter parsers and every installed Mason package. Plugins are
-- updated separately with `Lazy! sync`, which also rewrites lazy-lock.json.
-- DRY_RUN=1 only lists outdated Mason packages.
local dry = vim.env.DRY_RUN == "1"

local function say(msg)
	io.stdout:write(msg .. "\n")
end

if not dry then
	say("treesitter: updating parsers...")
	require("nvim-treesitter").update():wait(600000)
end

local registry = require("mason-registry")
local refreshed, pending, failed = false, 0, 0
registry.refresh(function()
	for _, pkg in ipairs(registry.get_installed_packages()) do
		local current, latest = pkg:get_installed_version(), pkg:get_latest_version()
		if current ~= latest then
			say(("mason: %s %s -> %s%s"):format(pkg.name, current, latest, dry and " (dry run)" or ""))
			if not dry then
				pending = pending + 1
				pkg:install({ version = latest }, function(ok)
					if not ok then
						failed = failed + 1
						say("mason: FAILED " .. pkg.name)
					end
					pending = pending - 1
				end)
			end
		end
	end
	refreshed = true
end)
vim.wait(900000, function()
	return refreshed and pending == 0
end, 200)
say(("mason: done%s"):format(failed > 0 and (" (" .. failed .. " failed)") or ""))
