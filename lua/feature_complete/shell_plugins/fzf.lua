local h = require "helpers"
local fzf = require "fzf"

-- :h cursor-blinking
vim.opt.guicursor:append "a:blinkon0"

local default_opts = {
  "--cycle",
  [[--preview-window='up:40%']],
  [[--bind='ctrl-d:preview-half-page-down']],
  [[--bind='ctrl-u:preview-half-page-up']],
  [[--bind='ctrl-h:backward-char']],
  [[--bind='ctrl-l:forward-char']],
  [[--bind='ctrl-w:forward-word+forward-char']],
  [[--bind='ctrl-b:backward-word']],
  [[--preview-border='sharp']],
  [[--header-border='sharp']],
}

local multi_select_opts = {
  "--multi",
  [[--bind='ctrl-s:toggle-all']],
  [[--bind='tab:select+up']],
  [[--bind='shift-tab:down+deselect']],
}

local qf_preview_opts = {
  [[--preview='bat --style=numbers --color=always {1} --highlight-line {2}']],
  [[--preview-window='+{2}/3']],
}

--- @type string?
local picker_title = nil

vim.api.nvim_create_autocmd("User", {
  group = vim.api.nvim_create_augroup("FzfWindowOpts", { clear = true }),
  pattern = "FzfOpen",
  callback = function(ev)
    --- @type vim.api.keyset.win_config
    local config = { border = "single" }
    if picker_title ~= nil then
      config.title = picker_title
      picker_title = nil
    end
    vim.api.nvim_win_set_config(ev.data.winnr, config)
  end,
})

--- @param script string script run before reloading the entries
--- @param list_script string script that lists the entries again
--- @return string
local reload_bind = function(script, list_script)
  local action = ("ctrl-x:reload(%s; %s)"):format(fzf.script(script), fzf.script(list_script))
  return "--bind=" .. vim.fn.shellescape(action)
end

vim.keymap.set("n", "<leader>l", function()
  picker_title = "Marks"
  fzf.global_marks {
    height = 0.5,
    options = h.tbl.extend(
      { reload_bind("delete_mark", "global_marks") },
      default_opts,
      multi_select_opts
    ),
  }
end, { desc = "fzf global marks" })

vim.keymap.set("n", "<leader>b", function()
  picker_title = "Buffers"
  fzf.buffers {
    height = 0.5,
    options = h.tbl.extend(
      { reload_bind("delete_buffer", "get_buffers") },
      default_opts,
      multi_select_opts
    ),
  }
end, { desc = "fzf buffers" })

vim.keymap.set("n", "<leader>zu", function()
  picker_title = "Registers"
  fzf.registers { height = 0.5, options = default_opts }
end, { desc = "fzf register" })

vim.keymap.set("n", "<leader>z;", function()
  picker_title = "Command history"
  fzf.command_history { height = 0.5, options = default_opts }
end, { desc = "fzf command history" })

local function run_cmd(cmd_parts)
  local err, stdout = vim.async.await(h.async.system(cmd_parts))
  if err ~= nil then
    vim.notify(err --[[@as string]], vim.log.levels.ERROR)
  end
  if stdout == nil then
    return {}
  end
  return vim.split(stdout --[[@as string]], "\n", { trimempty = true })
end

--- @class IndexAndWorktree
--- @field index string
--- @field working { lines: string[], str: string }

--- @param filepath string
local function read_index_and_worktree(filepath)
  local read_err, working = vim.async.await(h.fs.readfile(filepath))
  if read_err ~= nil then
    return read_err, nil
  end

  local index_lines = run_cmd { "git", "show", (":%s"):format(filepath) }
  return nil, {
    index = table.concat(index_lines, "\n") .. "\n",
    working = working,
  }
end

vim.keymap.set(
  "n",
  "gli",
  h.async.cb(function()
    local changed_files = run_cmd { "git", "diff", "--name-only" }

    --- @type vim.quickfix.entry[]
    local qf_entries = {}

    for _, filepath in ipairs(changed_files) do
      local read_err, file_contents = read_index_and_worktree(filepath)
      if read_err ~= nil or file_contents == nil then
        goto continue
      end

      vim.text.diff(file_contents.index, file_contents.working.str, {
        on_hunk = function(start_old_1i, count_old, start_new_1i, count_new)
          local raw_hunk = { start_old_1i, count_old, start_new_1i, count_new }

          local hunk = require("git-hunks").unpack_indices_hunk(raw_hunk)
          if hunk.kind == "deletion" then
            return
          end

          local content = file_contents.working.lines[hunk.start_new_1i]

          --- @type vim.quickfix.entry
          local entry = {
            filename = filepath,
            lnum = hunk.start_new_1i,
            col = 1,
            text = content,
          }
          table.insert(qf_entries, entry)
        end,
      })

      ::continue::
    end

    local untracked_files = run_cmd { "git", "ls-files", "--others", "--exclude-standard" }
    for _, untracked_file in ipairs(untracked_files) do
      --- @type vim.quickfix.entry
      local entry = {
        filename = untracked_file,
        lnum = 1,
        col = 1,
        text = "[untracked]",
      }
      table.insert(qf_entries, entry)
    end

    if #qf_entries == 0 then
      return vim.notify("No git hunks found", vim.log.levels.WARN)
    end
    h.async.ensure_main_loop()

    local qf_lists = h.qf.filter(function(qf_list)
      return vim.tbl_get(qf_list, "context", "name") ~= "hunks" and #qf_list.items > 0
    end)
    h.qf.replace(qf_lists)

    vim.fn.setqflist({}, " ", { items = qf_entries, context = { name = "hunks" } })
    return vim.cmd.copen()
  end)
)

vim.keymap.set(
  "n",
  "glu",
  h.async.cb(function()
    local changed_files = run_cmd { "git", "diff", "--name-only" }

    --- @type vim.quickfix.entry[]
    local qf_entries = {}

    for _, filepath in ipairs(changed_files) do
      local read_err, file_contents = read_index_and_worktree(filepath)
      if read_err ~= nil or file_contents == nil then
        goto continue
      end

      local raw_hunks = vim.text.diff(file_contents.index, file_contents.working.str, {
        result_type = "indices",
      })
      if raw_hunks == nil then
        goto continue
      end

      local first_hunk = raw_hunks[1]
      if first_hunk == nil then
        goto continue
      end

      local hunk = require("git-hunks").unpack_indices_hunk(first_hunk)
      local row_1i = (function()
        if hunk.kind == "deletion" then
          return hunk.after_new_1i_visible
        end
        return hunk.start_new_1i
      end)()

      --- @type vim.quickfix.entry
      local entry = {
        filename = filepath,
        lnum = row_1i,
        col = 1,
      }
      table.insert(qf_entries, entry)

      ::continue::
    end

    local untracked_files = run_cmd { "git", "ls-files", "--others", "--exclude-standard" }
    for _, untracked_file in ipairs(untracked_files) do
      --- @type vim.quickfix.entry
      local entry = {
        filename = untracked_file,
        lnum = 1,
        col = 1,
        text = "[untracked]",
      }
      table.insert(qf_entries, entry)
    end

    if #qf_entries == 0 then
      return vim.notify("No changed files", vim.log.levels.WARN)
    end
    h.async.ensure_main_loop()

    local qf_lists = h.qf.filter(function(qf_list)
      return vim.tbl_get(qf_list, "context", "name") ~= "diff-files" and #qf_list.items > 0
    end)
    h.qf.replace(qf_lists)

    vim.fn.setqflist({}, " ", { items = qf_entries, context = { name = "diff-files" } })
    return vim.cmd.copen()
  end)
)

local git_preview_script = vim.fs.joinpath(vim.fn.stdpath "config", "fzf_scripts", "git_preview.sh")
vim.keymap.set("n", "<leader>i", function()
  local diff_opts_tbl = {
    [[--with-nth='{2}']],
    ([[--preview='%s {2}']]):format(git_preview_script),
    [[--preview-window='up:60%']],
    reload_bind("restore_git_file", "get_git_status"),
  }

  fzf.git_status {
    height = 1,
    options = h.tbl.extend(default_opts, multi_select_opts, diff_opts_tbl),
  }
end, { desc = "fzf git diff" })

local rg_base_flags = { "--hidden", "-i", "-g", "!.git/**/*" }

local rg_header = table.concat({
  "<C-r> (ripgrep) | <C-f> (fzf)",
  "-i --ignore-case | -s --case-sensitive | -S --smart-case | -w --word-regexp",
  "-F --fixed-strings | -g --glob= | -t --type= | -. --hidden",
}, "\n")

--- @class RgOpts
--- @field bind_start? string
--- @field exclude? string[]

--- @param query string shell text following the base flags, e.g. "-S -F -- ''"
--- @param opts? RgOpts
local function rg(query, opts)
  local rg_opts = vim.nonnil(opts, {})
  picker_title = "rg"
  fzf.rg {
    flags = rg_base_flags,
    query = query,
    bind_start = rg_opts.bind_start,
    exclude = rg_opts.exclude,
    height = 1,
    options = h.tbl.extend(default_opts, multi_select_opts, qf_preview_opts, {
      "--header=" .. vim.fn.shellescape(rg_header),
    }),
  }
end

vim.keymap.set("n", "<leader>zf", function()
  picker_title = "Qf list"
  fzf.quickfix_list {
    height = 1,
    options = h.tbl.extend(default_opts, multi_select_opts, qf_preview_opts),
  }
end, { desc = "fzf current quickfix list" })

vim.keymap.set("n", "<leader>zs", function()
  vim.cmd.cclose()
  picker_title = "Qf stack"
  fzf.quickfix_stack { height = 0.5, options = default_opts }
end, { desc = "fzf quickfix stack" })

vim.keymap.set("n", "/", function()
  picker_title = "/"
  fzf.buffer_lines {
    height = 0.5,
    options = h.tbl.extend({ "--print-query" }, default_opts),
  }
end, { desc = "fzf lines in the buf" })

vim.keymap.set("n", "<leader>zr", function()
  picker_title = "Replay last search"
  fzf.replay()
end, { desc = "fzf replay" })

local exact_search_flags = "-w -s -F"
local exclude_flags = "-g '!*test*' -g '!*spec*' -g '!*.json'"

vim.keymap.set("n", "<leader>a", function()
  rg("-S -F -- ''", { bind_start = "backward-char" })
end, { desc = "fzf rg" })

local exclude_import_pattern = "^[^|]*[|][^|]*[|][^|]*[|]import"

local get_exclude_cursor_pattern = function()
  local row_1i = unpack(vim.api.nvim_win_get_cursor(0))
  local cwd = vim.uv.cwd()
  assert(cwd ~= nil)

  local relative = vim.fs.relpath(cwd, vim.api.nvim_buf_get_name(0))
  return ("^%s[|]%s[|][^|]*[|][^|]*"):format(relative, row_1i)
end

vim.keymap.set("n", "<leader>zi", function()
  rg(("%s -S -F -- ''"):format(exclude_flags), {
    bind_start = "backward-char",
    exclude = { exclude_import_pattern, get_exclude_cursor_pattern() },
  })
end, { desc = "fzf rg" })

vim.keymap.set("n", "<leader>o", function()
  local cword = vim.fn.expand "<cword>"
  rg(("%s -- %s"):format(exact_search_flags, vim.fn.shellescape(cword)), {
    bind_start = "beginning-of-line",
  })
end, { desc = "fzf rg with exact search flags" })

vim.keymap.set("v", "<leader>o", function()
  local text = h.utils.visual_selection()
  if text == "" then
    return
  end
  rg(("%s -- %s"):format(exact_search_flags, vim.fn.shellescape(text)), {
    bind_start = "beginning-of-line",
  })
end, { desc = "fzf rg with exact search flags" })

vim.keymap.set("n", "<leader>zo", function()
  local cword = vim.fn.expand "<cword>"
  rg(("%s %s -- %s"):format(exact_search_flags, exclude_flags, vim.fn.shellescape(cword)), {
    bind_start = "beginning-of-line",
    exclude = { exclude_import_pattern, get_exclude_cursor_pattern() },
  })
end, { desc = "fzf rg with exact search, exclude flags" })

vim.keymap.set("v", "<leader>zo", function()
  local text = h.utils.visual_selection()
  if text == "" then
    return
  end
  rg(("%s %s -- %s"):format(exact_search_flags, exclude_flags, vim.fn.shellescape(text)), {
    bind_start = "beginning-of-line",
  })
end, { desc = "fzf rg with exact search, exclude flags" })

local function get_stripped_filename()
  local abs_path = vim.api.nvim_buf_get_name(0)

  local start_idx = abs_path:find "wf_modules"
  if start_idx == nil then
    vim.notify("`wf_modules` not found in the filepath!", vim.log.levels.WARN)
    return nil
  end
  local stripped_start = abs_path:sub(start_idx)
  local dot_idx = stripped_start:find "%." -- % escapes
  if dot_idx then
    stripped_start = stripped_start:sub(1, dot_idx - 1)
  end

  return stripped_start
end

vim.keymap.set("n", "<leader>zw", function()
  local stripped_filename = get_stripped_filename()
  if stripped_filename == nil then
    return
  end

  rg(("-- %s"):format(vim.fn.shellescape(stripped_filename)))
end, { desc = "fzf rg starting with `wf_modules`" })

vim.keymap.set("n", "<leader>yw", function()
  local stripped_filename = get_stripped_filename()
  if stripped_filename == nil then
    return
  end

  h.utils.set_and_rotate(stripped_filename)
end, { desc = "Yank a file name starting with `wf_modules`" })

local single_select_opts = {
  [[--bind='tab:up']],
  [[--bind='shift-tab:down']],
}

vim.ui.select = fzf.ui_select_with {
  height = 0.5,
  options = h.tbl.extend({ [[--ghost='Select']] }, default_opts, single_select_opts),
}
