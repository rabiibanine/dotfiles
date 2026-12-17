vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("rabii.config.options")
require("rabii.config.keymaps")
require("rabii.config.autocmds")
require("rabii.config.lazy")
require("rabii.config.theme").setup() -- after lazy: needs the colorscheme plugins
require("rabii.config.sql")
