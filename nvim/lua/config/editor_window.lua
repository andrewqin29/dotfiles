-- The editor is home for the file explorer and the diagnostics panel: leaving
-- either goes to the editor window you were last in, however you got there.
local M = {}

local function is_editor(win)
  if vim.api.nvim_win_get_config(win).relative ~= "" then return false end
  local bo = vim.bo[vim.api.nvim_win_get_buf(win)]
  return bo.buftype == "" or bo.filetype == "alpha"
end

vim.api.nvim_create_autocmd("WinLeave", {
  callback = function()
    local win = vim.api.nvim_get_current_win()
    if is_editor(win) then vim.t.last_editor = win end
  end,
})

-- Focus this tab's last editor window, or another one if it has closed. With
-- no editor at all (only a terminal, say), go to the previous window.
function M.focus()
  local editors = vim.tbl_filter(is_editor, vim.api.nvim_tabpage_list_wins(0))
  local target = vim.list_contains(editors, vim.t.last_editor) and vim.t.last_editor or editors[1]
  if target then vim.api.nvim_set_current_win(target) else vim.cmd.wincmd("p") end
end

return M
