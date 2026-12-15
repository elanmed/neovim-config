require "first"

vim.o.loadplugins = false
vim.o.shada = ""
vim.o.scrolloff = 0
vim.o.autoindent = false
vim.o.showtabline = 0
vim.o.laststatus = 0

vim.cmd.filetype "off"
vim.cmd.syntax "off"

require "shared/abbrev"
require "shared/keymaps"
require "shared/movements"
require "shared/options"
require "shared/pairs"
require "barebones"
require "feature_complete.vim_plugins.colorscheme"

vim.keymap.set({ "i", "n" }, "<C-w>", "<esc>:wq<cr>", { nowait = true })
vim.keymap.set({ "i", "n" }, "<C-t>", "<esc>:q!<cr>", { nowait = true })
