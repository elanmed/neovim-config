--- @param direction "gj"|"gk"|"j"|"k"
--- @param num_lines number
local function smooth_scroll(direction, num_lines)
  local count = 0
  local function step()
    if count < num_lines then
      vim.cmd.normal { direction, bang = true }
      count = count + 1
      vim.defer_fn(step, 10)
    end
  end
  step()
end

local function get_half_page_lines()
  return math.floor(vim.api.nvim_win_get_height(0) / 2) - 1
end

vim.keymap.set({ "n", "v" }, "<C-d>", function()
  smooth_scroll("gj", get_half_page_lines())
end, { desc = "Smooth-scroll a half-page down" })

vim.keymap.set({ "n", "v" }, "<C-u>", function()
  smooth_scroll("gk", get_half_page_lines())
end, { desc = "Smooth-scroll a half-page up" })

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("SmoothScroll", { clear = true }),
  callback = function(ev)
    local bname = vim.api.nvim_buf_get_name(ev.buf)
    local line_count = vim.api.nvim_buf_line_count(ev.buf)
    if
      require("helpers").utils.is_big_file { bname = bname, line_count = line_count }
      or ev.match == "java"
    then
      vim.keymap.set({ "n", "v" }, "<C-d>", "<C-d>", { buffer = true })
      vim.keymap.set({ "n", "v" }, "<C-u>", "<C-u>", { buffer = true })
    end
  end,
})
