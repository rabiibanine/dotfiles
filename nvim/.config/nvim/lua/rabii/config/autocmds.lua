local augroup = vim.api.nvim_create_augroup
local autocmd = vim.api.nvim_create_autocmd

-- Highlight briefly on yank
autocmd("TextYankPost", {
	group = augroup("rabii_highlight_yank", { clear = true }),
	callback = function()
		vim.hl.on_yank()
	end,
})

-- Restore cursor to last position when reopening a file
autocmd("BufReadPost", {
	group = augroup("rabii_restore_cursor", { clear = true }),
	callback = function(args)
		-- commit messages / rebase todos should always start at the top
		if vim.tbl_contains({ "gitcommit", "gitrebase" }, vim.bo[args.buf].filetype) then
			return
		end
		local mark = vim.api.nvim_buf_get_mark(0, '"')
		local lcount = vim.api.nvim_buf_line_count(0)
		if mark[1] > 0 and mark[1] <= lcount then
			pcall(vim.api.nvim_win_set_cursor, 0, mark)
		end
	end,
})

-- Auto-resize splits when the terminal window is resized
autocmd("VimResized", {
	group = augroup("rabii_resize_splits", { clear = true }),
	callback = function()
		vim.cmd("tabdo wincmd =")
	end,
})

-- Trim trailing whitespace on save
autocmd("BufWritePre", {
	group = augroup("rabii_trim_whitespace", { clear = true }),
	pattern = "*",
	callback = function()
		local view = vim.fn.winsaveview()
		vim.cmd([[keeppatterns %s/\s\+$//e]])
		vim.fn.winrestview(view)
	end,
})

-- Soft wrap markdown files
autocmd("FileType", {
	group = augroup("rabii_markdown", { clear = true }),
	pattern = "markdown",
	callback = function()
		-- Presentation settings
		vim.opt_local.wrap = true -- Enable visual soft wrapping
		vim.opt_local.linebreak = true -- Wrap at words, not in the middle of a word
		vim.opt_local.breakindent = true -- Keep wrapped text aligned with list indent levels

		-- Fixed movement keymaps for responsive wrapped navigation
		local opts = { buffer = true }
		vim.keymap.set("n", "j", "gj", opts)
		vim.keymap.set("n", "k", "gk", opts)
		vim.keymap.set("n", "0", "g0", opts)
		vim.keymap.set("n", "$", "g$", opts)
	end,
})
