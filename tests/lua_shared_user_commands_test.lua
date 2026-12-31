local MiniTest = require "mini.test"
local test_helpers = require "tests._helpers"

local child = MiniTest.new_child_neovim()

local T = MiniTest.new_set {
  hooks = {
    pre_case = function()
      child.restart { "-u", "scripts/minimal_init.lua" }
      child.lua [[require "shared.user_commands"]]
    end,
    post_once = child.stop,
  },
}

T["Format"] = MiniTest.new_set()

T["Format"]["formats and writes the current buffer"] = function()
  local path = child.lua_func(test_helpers.open_file_buffer, { "a", "b", "c" })
  child.bo.equalprg = [[sed -e 's/^/x/']]

  child.cmd "silent Format"

  test_helpers.expect_lines(child, { "xa", "xb", "xc" })
  MiniTest.expect.equality(vim.fn.readfile(path), { "xa", "xb", "xc" })
  MiniTest.expect.equality(child.bo.modified, false)
end

T["Format"]["restores the cursor position"] = function()
  child.lua_func(test_helpers.open_file_buffer, { "a", "b", "c" })
  child.bo.equalprg = [[sed -e 's/^/x/']]
  child.api.nvim_win_set_cursor(0, { 3, 0 })

  child.cmd "silent Format"

  test_helpers.expect_cursor(child, { 3, 0 })
end

T["Format"]["aborts for readonly buffers"] = function()
  child.lua_func(test_helpers.open_file_buffer, { "a" })
  child.bo.equalprg = [[sed -e 's/^/x/']]
  child.bo.readonly = true
  child.lua_func(test_helpers.stub_notify)

  child.cmd "silent Format"

  MiniTest.expect.equality(test_helpers.get_calls(child, "notifications"), {
    { name = "notify", args = { "Aborting, readonly", vim.log.levels.WARN } },
  })
  test_helpers.expect_lines(child, { "a" })
end

T["Format"]["aborts for buffers with a non-normal buftype"] = function()
  child.lua_func(test_helpers.open_scratch_buffer, { "a" }, { 1, 0 })
  child.bo.equalprg = [[sed -e 's/^/x/']]
  child.lua_func(test_helpers.stub_notify)

  child.cmd "silent Format"

  MiniTest.expect.equality(test_helpers.get_calls(child, "notifications"), {
    { name = "notify", args = { "Aborting, buftype is not normal", vim.log.levels.WARN } },
  })
  test_helpers.expect_lines(child, { "a" })
end

T["Format"]["aborts for buffers with no name"] = function()
  child.lua_func(test_helpers.open_buffer, { "a" })
  child.lua_func(test_helpers.stub_notify)

  child.cmd "silent Format"

  MiniTest.expect.equality(test_helpers.get_calls(child, "notifications"), {
    { name = "notify", args = { "Aborting, buf has no name", vim.log.levels.WARN } },
  })
  test_helpers.expect_lines(child, { "a" })
end

return T
