vim.api.nvim_create_user_command("Format", function()
  if vim.bo.readonly then
    return vim.notify("Aborting, readonly", vim.log.levels.WARN)
  end

  if vim.bo.buftype ~= "" then
    return vim.notify("Aborting, buftype is not normal", vim.log.levels.WARN)
  end

  if vim.api.nvim_buf_get_name(0) == "" then
    return vim.notify("Aborting, buf has no name", vim.log.levels.WARN)
  end

  local view = vim.fn.winsaveview()
  vim.cmd "keepjumps normal! gg=G"
  vim.fn.winrestview(view)
  vim.cmd.write { mods = { silent = true } }
end, {})
