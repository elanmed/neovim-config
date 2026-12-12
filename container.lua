require "first"
require("helpers").utils.require_dir "shared"
require "barebones"
require "feature_complete.vim_plugins.colorscheme"

vim.o.scrolloff = 0

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("DisableIndentation", { clear = true }),
  callback = function(ev)
    vim.bo[ev.buf].autoindent = false
  end,
})

vim.g.clipboard = {
  name = "my-clipboard",
  copy = {
    ["+"] = { "nc", "--send-only", "host.docker.internal", vim.env.COPY_PORT },
    ["*"] = { "nc", "--send-only", "host.docker.internal", vim.env.COPY_PORT },
  },
  paste = {
    ["+"] = { "nc", "--recv-only", "host.docker.internal", vim.env.PASTE_PORT },
    ["*"] = { "nc", "--recv-only", "host.docker.internal", vim.env.PASTE_PORT },
  },
  cache_enabled = false,
}

vim.keymap.set({ "i", "n" }, "<C-w>", "<esc>:wq<cr>", { nowait = true })
vim.keymap.set({ "i", "n" }, "<C-t>", "<esc>:q!<cr>", { nowait = true })
