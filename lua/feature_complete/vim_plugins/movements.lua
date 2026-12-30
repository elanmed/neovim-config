local marks = require "marks"
vim.g.marks = {
  highlight_char_set = marks.char_sets.local_marks .. marks.char_sets.global_marks .. "<>^",
}

-- TODO: good candidate to delete
vim.keymap.set("n", "]a", function()
  marks.navigate_buffer_marks { direction = "next" }
end)
vim.keymap.set("n", "[a", function()
  marks.navigate_buffer_marks { direction = "prev" }
end)
vim.keymap.set("n", "]r", function()
  marks.navigate_global_marks { direction = "next" }
end)
vim.keymap.set("n", "[r", function()
  marks.navigate_global_marks { direction = "prev" }
end)
vim.keymap.set("n", "<leader>ml", function()
  marks.toggle_next_local_mark()
end)
vim.keymap.set("n", "<leader>mg", function()
  marks.toggle_next_global_mark()
end)
vim.keymap.set("n", "<leader>me", function()
  marks.refresh_signs()
end)
vim.keymap.set("n", "<leader>md", function()
  marks.delete_buffer_marks()
end)
vim.keymap.set("n", "<leader>mf", function()
  marks.global_marks_to_qf_list()
end)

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
