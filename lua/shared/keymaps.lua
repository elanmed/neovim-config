vim.keymap.set("i", "<C-x><C-j>", "<C-x><C-]>", { desc = "Tag completion" })
vim.keymap.set("i", "<C-p>", function()
  if vim.fn.pumvisible() ~= 0 then
    return "<C-p>"
  else
    return "<C-o>:Snippet<space>"
  end
end, { expr = true, desc = "Insert a snippet" })
vim.keymap.set("n", "<leader>h", ":tab help<space>", { desc = ":help" })
vim.keymap.set("n", "-", "<nop>", { desc = "Unmap dir map" })
vim.keymap.set("n", "J", "gJ", { desc = "J without whitespace" })
vim.keymap.set("n", "<leader>c", vim.cmd.copen, { desc = ":copen" })
vim.keymap.set("n", "<leader>/v", "/\\V", { desc = "/ without regex" })
vim.keymap.set("n", "<leader>/c", "/\\C<left><left>", { desc = "/ case sensitive" })
vim.keymap.set("n", "<leader>/w", "/\\<\\><left><left>", { desc = "/ word sensitive" })
vim.keymap.set(
  "n",
  "<leader>/e",
  "/\\<\\>\\C<left><left><left><left>",
  { desc = "/ case and word sensitive" }
)
vim.keymap.set(
  "n",
  "<leader>/s",
  ":%s/\\<\\>\\C/<left><left><left><left><left>",
  { desc = "%s in the current buffer, case and word sensitive" }
)
vim.keymap.set("n", "<leader>n", vim.cmd.nohlsearch, { desc = "Turn off highlighting" })
vim.keymap.set("n", "<leader>x", vim.cmd.tabclose, { desc = "Close the current tab" })
vim.keymap.set("n", "<leader>;", ":", { desc = ":" })
vim.keymap.set("n", "x", [["_x]], { desc = "x to the black hole buffer" })
vim.keymap.set("n", "X", [["_X]], { desc = "X to the black hole buffer" })
vim.keymap.set("n", "c", [["_c]], { desc = "c to the black hole buffer" })
vim.keymap.set("n", "C", [["_C]], { desc = "C to the black hole buffer" })
vim.keymap.set("n", "v", [[m`v]], { desc = "v with a jump" })
vim.keymap.set("n", "d", [[m`d]], { desc = "v with a jump" })
vim.keymap.set("n", "`", "'", { desc = "Backtick to apostraphe" })
vim.keymap.set("n", "``", "''", { desc = "Backtick to apostrape" })
vim.keymap.set("n", "<leader>P", function()
  vim.cmd.pu { bang = true }
end, { desc = "Put on the line above" })
vim.keymap.set("n", "<leader>p", vim.cmd.pu, { desc = "Put on the line below" })
vim.keymap.set("n", "<leader>e", vim.cmd.edit)
vim.keymap.set("n", "j", function()
  if vim.v.count > 0 then
    return [[m']] .. vim.v.count .. "j"
  end
  return "gj"
end, { desc = "j with display lines", expr = true })
vim.keymap.set("n", "k", function()
  if vim.v.count > 0 then
    return [[m']] .. vim.v.count .. "k"
  end
  return "gk"
end, { desc = "k with display lines", expr = true })
vim.keymap.set("n", "$", "g$", { desc = "$ with display lines" })
vim.keymap.set("n", "0", "g0", { desc = "0 with display lines" })
vim.keymap.set("i", "<C-/>", "<C-o>gcc", { remap = true, desc = "Comment the current line" })
vim.keymap.set("n", "<C-/>", "gcc", { remap = true, desc = "Comment the current line" })
vim.keymap.set("v", "<C-/>", function()
  local comment = "gc"
  local reselect_last = "gv"
  return comment .. reselect_last
end, { expr = true, remap = true, desc = "Comment the visual selection" })

vim.keymap.set("n", "<leader>ur", function()
  require("helpers").utils.set_and_rotate(vim.fn.getreg "r")
end)
vim.keymap.set("n", "<leader>ua", function()
  require("helpers").utils.set_and_rotate(vim.fn.getreg "a")
end)
vim.keymap.set("n", "<leader>ud", function()
  require("helpers").utils.set_and_rotate(vim.fn.getreg "d")
end)
vim.keymap.set("n", "<leader>ub", function()
  require("helpers").utils.set_and_rotate(vim.fn.getreg "b")
end)

vim.keymap.set("n", "<leader>yc", function()
  local z_register = [["z]]
  local yank_line = "yy"
  local comment_line = "gcc"
  local put = "p"
  return z_register .. yank_line .. comment_line .. z_register .. put
end, { expr = true, remap = true, desc = "Yank the current line, comment it, and put it below" })

vim.keymap.set("v", "<leader>yc", function()
  local z_register = [["z]]
  local yank_and_unselect = "y"
  local move_to_end_selection = "`>"
  local put = "p"
  local reselect_last = "gv"
  local comment_selection = "gc"
  return z_register
    .. yank_and_unselect
    .. reselect_last
    .. comment_selection
    .. move_to_end_selection
    .. z_register
    .. put
end, { expr = true, remap = true, desc = "Yank the current selection, comment, and put it below" })

vim.keymap.set("v", "<leader>yp", function()
  local z_register = [["z]]
  local yank_and_unselect = "y"
  local move_to_end_selection = "`>"
  local put = "p"
  return z_register .. yank_and_unselect .. move_to_end_selection .. z_register .. put
end, { expr = true, desc = "Yank and put the visual selection" })

vim.keymap.set("n", "<leader>ya", function()
  local abs_path = vim.api.nvim_buf_get_name(0)
  require("helpers").utils.set_and_rotate(abs_path)
end, { desc = "Yank the absolute path of the current buffer" })

vim.keymap.set("n", "<leader>ye", function()
  local cwd = vim.uv.cwd()
  if cwd == nil then
    return vim.notify("cwd is nil", vim.log.levels.WARN)
  end

  local bname = vim.api.nvim_buf_get_name(0)
  if bname == "" then
    return vim.notify("buffer is unnamed", vim.log.levels.WARN)
  end

  local rel_path = vim.fs.relpath(cwd, bname)
  if rel_path == nil then
    return vim.notify("relpath is nil", vim.log.levels.WARN)
  end
  local row_1i, col_0i = unpack(vim.api.nvim_win_get_cursor(0))
  local col_1i = col_0i + 1
  local formatted = ("%s|%d|%d\n\n"):format(rel_path, row_1i, col_1i)
  require("helpers").utils.set_and_rotate(formatted)
end, { desc = "Yank the relative path of the current buffer alone with the linE" })

vim.keymap.set("n", "<leader>yr", function()
  local cwd = vim.uv.cwd()
  if cwd == nil then
    return vim.notify("cwd is nil", vim.log.levels.WARN)
  end

  local bname = vim.api.nvim_buf_get_name(0)
  if bname == "" then
    return vim.notify("buffer is unnamed", vim.log.levels.WARN)
  end

  local rel_path = vim.fs.relpath(cwd, bname)
  if rel_path == nil then
    return vim.notify("relpath is nil", vim.log.levels.WARN)
  end

  require("helpers").utils.set_and_rotate(rel_path)
end, { desc = "Yank the relative path of the current buffer" })

vim.keymap.set("n", "<leader>yf", function()
  local qf_list = vim.fn.getqflist { items = 0, context = 0, title = 0, idx = 0 }
  --- @diagnostic disable-next-line: param-type-mismatch
  vim.fn.setqflist({}, " ", qf_list)
  vim.notify("Duplicated the current quickfix list", vim.log.levels.INFO)
end, { desc = "Duplicate the current quickfix list" })

-- https://stackoverflow.com/a/9407015
local function next_closed_fold(direction)
  local view = vim.fn.winsaveview()
  local prev_line_num = 0
  local curr_line_num = view.lnum
  local is_open = true

  while curr_line_num ~= prev_line_num and is_open do
    vim.cmd("normal! z" .. direction)
    prev_line_num = curr_line_num
    curr_line_num = vim.fn.line "."
    is_open = vim.fn.foldclosed(curr_line_num) < 0
  end

  if is_open then
    vim.fn.winrestview(view)
    return
  end

  local fold_first_line = vim.fn.foldclosed(vim.fn.line ".")
  if fold_first_line > 0 then
    vim.fn.cursor(fold_first_line, 1)
  end
end

vim.keymap.set("n", "zv", "zcjVkk", { desc = "Visually select the current fold" })
vim.keymap.set("n", "zj", function()
  next_closed_fold "j"
end, { desc = "Navigate to the next closed fold" })
vim.keymap.set("n", "zk", function()
  next_closed_fold "k"
end, { desc = "Navigate to the prev closed fold" })
vim.keymap.set("n", "zt", "za", { desc = "Toggle fold" })
vim.keymap.set("n", "zT", "zA", { desc = "Toggle fold" })
vim.keymap.set("n", "z?", function()
  vim.notify(
    "common fold commands: z{t,T,c,C,o,O,R(open all folds),M(close all folds)}",
    vim.log.levels.INFO
  )
end, { desc = "Toggle fold" })
vim.keymap.set("n", "ze", "z=", { desc = "z=" })

vim.keymap.set("n", "<leader>q", vim.cmd.quit, { desc = ":q<cr>" })
vim.keymap.set("n", "q;", function()
  local is_command_window = vim.fn.getcmdwintype() ~= ""
  if is_command_window then
    vim.cmd.quit()
  else
    vim.cmd.normal "q:"
  end
end, { desc = "q:" })
vim.keymap.set("n", "<leader>ve", function()
  if vim.fn.reg_recording() == "" then
    return "qq"
  elseif vim.fn.reg_recording() == "q" then
    return "q"
  end
end, { expr = true, nowait = true, desc = "rEcord a macro" })
vim.keymap.set("n", "<C-e>", "@q", { desc = "rEplay the last macro" })
vim.keymap.set("n", "<C-a>", "Qj", { desc = "Add a cursor on the line below" })
vim.keymap.set("n", "<leader>vl", function()
  vim.cmd.normal { "zqgn", bang = true }
  vim.cmd.nohlsearch()
end, { desc = "Add a cursor to every match" })
vim.keymap.set("n", "*", function()
  vim.fn.setreg("/", ("\\<%s\\>\\C"):format(vim.fn.expand "<cword>"))
  vim.o.hlsearch = true
end, { silent = true, desc = "* but stay on the current search result" })

-- https://yobibyte.github.io/vim.html
vim.keymap.set("n", "<leader>'", function()
  vim.ui.input({ prompt = "$ " }, function(cmd)
    if cmd and cmd ~= "" then
      vim.cmd.vnew()
      vim.bo.buftype = "nofile"
      vim.bo.bufhidden = "wipe"
      vim.bo.buflisted = false
      vim.api.nvim_buf_set_lines(0, 0, -1, false, vim.fn.systemlist(cmd))
    end
  end)
end, { desc = "Execute a terminal command and output the result to a buffer" })

vim.keymap.set("c", "<C-c>", "<C-e><C-z>", { desc = "<C-e> and retrigger wildtrigger" })
vim.keymap.set("c", "<C-h>", function()
  if vim.fn.wildmenumode() == require("helpers").vimscript_true then
    return "<C-e><Left><C-z>"
  end
  return "<Left>"
end, { expr = true, desc = "<Left> and retrigger wildtrigger" })
vim.keymap.set("c", "<C-l>", function()
  if vim.fn.wildmenumode() == require("helpers").vimscript_true then
    return "<C-e><Right><C-z>"
  end
  return "<Right>"
end, { expr = true, desc = "<Right> and retrigger wildtrigger" })

-- https://vim.fandom.com/wiki/Moving_lines_up_or_down
vim.keymap.set("n", "<A-j>", [[:m .+1<CR>==]])
vim.keymap.set("n", "<A-k>", [[:m .-2<CR>==]])
vim.keymap.set("i", "<A-j>", [[<Esc>:m .+1<CR>==gi]])
vim.keymap.set("i", "<A-k>", [[<Esc>:m .-2<CR>==gi]])
vim.keymap.set("v", "<A-j>", [[:m '>+1<CR>gv=gv]])
vim.keymap.set("v", "<A-k>", [[:m '<-2<CR>gv=gv]])
vim.keymap.set("v", ">", ">gv", { desc = "indent, preserving the selecting" })
vim.keymap.set("v", "<", "<gv", { desc = "outdent, preserving the selecting" })

vim.keymap.set("n", "<leader>k", function()
  return "k" .. [["zyy]] .. vim.v.count .. "j" .. [["zp]]
end, { desc = "Yank the file vim.v.count above and put it on the current line", expr = true })
vim.keymap.set("n", "<leader>j", function()
  return "j" .. [["zyy]] .. vim.v.count .. "k" .. [["zp]]
end, { desc = "Yank the file vim.v.count below and put it on the current line", expr = true })

vim.keymap.set("n", "<C-j>", "<C-]>", { desc = "<C-]>" })
vim.keymap.set("n", "<C-k>", "<C-w><C-]>", { desc = "<C-w><C-]>" })

vim.keymap.set({ "n", "v" }, "<C-z>", function()
  vim.cmd.suspend()
end, { desc = "suspend" })

vim.keymap.set("n", "<leader>t", function()
  vim.cmd.source()
  vim.notify(":source " .. vim.api.nvim_buf_get_name(0), vim.log.levels.INFO)
end, { desc = ":source" })

vim.keymap.set("n", "<leader>w", function()
  local winnr = vim.api.nvim_open_win(0, false, { split = "below", win = 0 })
  vim.api.nvim_win_resize(0, -1, 1)
  vim.api.nvim_set_current_win(winnr)
  vim.notify("Duplicated buf and split win", vim.log.levels.INFO)
end)

vim.keymap.set("n", "<leader>mD", function()
  vim.cmd.delmarks "A-Za-z"
  pcall(require("marks").refresh_signs)
  vim.notify("Deleted all marks", vim.log.levels.INFO)
end)

vim.keymap.set({ "i", "c" }, "<C-r><C-;>", "<C-r>+")
vim.keymap.set({ "i", "c" }, "<C-r>;", "<C-r>+")
vim.keymap.set("i", "<C-h>", "<left>")
vim.keymap.set("i", "<C-l>", "<right>")

vim.keymap.set("i", "<C-a>", "<C-o>0")
vim.keymap.set("c", "<C-a>", "<Home><C-z>")
vim.keymap.set("i", "<C-e>", function()
  if vim.fn.pumvisible() ~= 0 then
    return "<C-e>"
  end
  return "<C-o>$"
end, { expr = true })
vim.keymap.set("c", "<C-e>", "<End><C-z>")
vim.keymap.set("i", "<C-w>", "<C-o>w")
vim.keymap.set("c", "<C-w>", "<S-Right><C-z>")
vim.keymap.set("i", "<C-b>", "<C-o>b")
vim.keymap.set("c", "<C-b>", "<S-Left><C-z>")

vim.keymap.set("i", "<C-j>", "<down>")
vim.keymap.set("i", "<C-k>", "<up>")

vim.keymap.set("i", "<C-g>", function()
  local row_1i, col_0i = unpack(vim.api.nvim_win_get_cursor(0))
  local row_0i = row_1i - 1
  local col_1i = col_0i + 1
  local line = vim.api.nvim_get_current_line()

  local col_1i_excl = col_1i - 1
  -- \- makes it non-greedy
  -- () is a capture group, returns what's inside
  local tag_content = line:sub(1, col_1i_excl):match ".*<(.-)>.*$"
  if tag_content == nil then
    return vim.notify("No matching tag", vim.log.levels.WARN)
  end

  local closing_tag
  if tag_content == "" then
    closing_tag = "</>"
  else
    -- match non-whitespace characters from the start
    local tag_name = tag_content:match "^%S+"
    if tag_name == nil then
      return vim.notify("Invalid tag name", vim.log.levels.ERROR)
    end
    if tag_name:sub(1, 1) == "/" then
      return vim.notify("No matching tag", vim.log.levels.WARN)
    end
    closing_tag = "</" .. tag_name .. ">"
  end

  vim.api.nvim_buf_set_lines(0, row_0i, row_0i + 1, true, {
    line:sub(1, col_1i_excl) .. closing_tag .. line:sub(col_1i),
  })
end, { desc = "Close the html tag to left of the cursor" })

-- abcdefghijklmnopqrstuvwxyz
-- ------------m---q----v---z used by the os
-- ---d--g-i--l--o--r--u-w--- used in default normal mode keymaps
-- abc-ef---jk--n-p---t------ used in custom normal mode keymaps
-- -bcd-fg-ijk-mnopq--tuvw--z used
-- -------h----------s----xy- available in normal

-- abcdefghijklmnopqrstuvwxyz
-- ------------m---q----v---z used by the os
-- -----------------r-----xy- used in default insert mode keymaps
-- -bc-e-gh-jkl---p---------- used in custom insert mode keymaps
-- -bc-e-gh-jklm--pqr---v-xyz used
-- a--d-f--i----no---stu-w--- available in insert

-- normal + insert mode actions:
-- close floating popup (c)
-- toggle virtual lines (t)

-- (only normal)
-- add a cursor on the line below (a)
-- toggle git file diff (b)
-- scroll down (d)
-- replay the q macro (e)
-- toggle file tree (f)
-- jump to tag (j)
-- jump to tag in a split (k)
-- next qf item (n)
-- prev qf item (p)
-- scroll up (u)

-- (only insert)
-- back a word (b)
-- end of word (e)
-- trigger html closing tag (g)
-- move left (h)
-- move down (j)
-- move up (k)
-- move right (l)
-- trigger snippet (p)
