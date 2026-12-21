-- Close the current buffer, back to the dashboard after the last one. On the
-- dashboard, or in an empty editor, quit.

local function listed_count()
  return #vim.fn.getbufinfo({ buflisted = 1 })
end

local function is_blank()
  return vim.api.nvim_buf_get_name(0) == "" and not vim.bo.modified
    and vim.api.nvim_buf_line_count(0) == 1 and vim.api.nvim_get_current_line() == ""
end

-- Swap the current blank buffer for the dashboard, in every window showing it.
local function show_dashboard()
  vim.cmd.stopinsert()
  vim.bo.bufhidden = "wipe"
  vim.bo.buflisted = false
  for _, win in ipairs(vim.fn.win_findbuf(vim.api.nvim_get_current_buf())) do
    vim.api.nvim_win_call(win, function() vim.cmd.Alpha() end)
  end
end

return function()
  if vim.bo.filetype == "alpha" and listed_count() == 0 then
    vim.cmd.qall()
    return
  end
  -- Leave the file explorer, terminals and other plugin windows alone.
  if not vim.bo.buflisted or vim.bo.buftype ~= "" then return end
  if is_blank() then
    if listed_count() == 1 then vim.cmd.qall() end
    return
  end

  Snacks.bufdelete()
  -- Snacks creates a blank buffer when the last file closes.
  if is_blank() and vim.bo.buftype == "" and listed_count() == 1 then show_dashboard() end
end
