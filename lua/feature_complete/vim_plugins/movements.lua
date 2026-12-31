local marks = require "marks"
vim.g.marks = {
  highlight_char_set = "<>^",
}

vim.keymap.set("n", "<leader>mt", function()
  local cursor_first = vim.api.nvim_win_get_cursor(0)
  vim.api.nvim_buf_set_mark(0, "y", cursor_first[1], cursor_first[2], {})

  vim.cmd [[execute "normal \<Plug>(MatchitNormalForward)"]]

  local cursor_second = vim.api.nvim_win_get_cursor(0)
  vim.api.nvim_buf_set_mark(0, "z", cursor_second[1], cursor_second[2], {})

  vim.cmd [[execute "normal \<Plug>(MatchitNormalForward)"]]

  marks.refresh_signs()
end)

vim.keymap.set("n", "<leader>s", function()
  require("seek").seek()
end)

vim.keymap.set({ "n", "v" }, "f", "m`<Plug>FtHighlight_f", { remap = true })
vim.keymap.set("o", "f", "<Plug>FtHighlight_f", { remap = true })

vim.keymap.set({ "n", "v" }, "F", "m`<Plug>FtHighlight_F", { remap = true })
vim.keymap.set("o", "F", "<Plug>FtHighlight_F", { remap = true })

vim.keymap.set({ "n", "v" }, "t", "m`<Plug>FtHighlight_t", { remap = true })
vim.keymap.set("o", "t", "<Plug>FtHighlight_t", { remap = true })

vim.keymap.set({ "n", "v" }, "T", "m`<Plug>FtHighlight_T", { remap = true })
vim.keymap.set("o", "T", "<Plug>FtHighlight_T", { remap = true })
