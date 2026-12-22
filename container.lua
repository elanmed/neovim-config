require "first"

vim.o.loadplugins = false
vim.o.shada = ""

vim.cmd.filetype "off"
vim.cmd.syntax "off"

require "shared/abbrev"
require "shared/keymaps"
require "shared/movements"
require "shared/options"
require "shared/pairs"
require "barebones"
require "feature_complete.vim_plugins.colorscheme"

vim.o.scrolloff = 0
vim.o.autoindent = false
vim.o.showtabline = 0
vim.o.laststatus = 0

vim.keymap.set({ "i", "n" }, "<C-w>", "<esc>:wq<cr>", { nowait = true })
vim.keymap.set({ "i", "n" }, "<C-t>", "<esc>:q!<cr>", { nowait = true })

-- local bottom_align_ns = vim.api.nvim_create_namespace "BottomAlign"
--
-- vim.api.nvim_create_autocmd({ "VimEnter", "TextChanged", "TextChangedI", "VimResized" }, {
--   group = vim.api.nvim_create_augroup("BottomAlign", { clear = true }),
--   callback = function()
--     local win = vim.api.nvim_get_current_win()
--     local buf = vim.api.nvim_get_current_buf()
--     vim.api.nvim_buf_clear_namespace(buf, bottom_align_ns, 0, -1)
--     local padding = math.floor(vim.api.nvim_win_get_height(win) * 3 / 4)
--       - vim.api.nvim_win_text_height(win, {}).all
--     if padding <= 0 then
--       return
--     end
--
--     local virt_lines = {}
--     for _ = 1, padding do
--       table.insert(virt_lines, { { "" } })
--     end
--     vim.api.nvim_buf_set_extmark(
--       buf,
--       bottom_align_ns,
--       0,
--       0,
--       { virt_lines = virt_lines, virt_lines_above = true }
--     )
--     vim.fn.winrestview { topline = 1, topfill = padding }
--   end,
-- })
