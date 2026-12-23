-- :reload: start Neovim again in place, for changes to the config, plugins or Neovim itself,
-- with the same files, splits, tabs and cursor. It's Neovim's own :restart, which keeps those
-- in a session. Panels aren't files, so they're closed for it; the file explorer comes back.

-- What a session keeps: no terminals or windows with nothing in them.
vim.opt.sessionoptions = { "buffers", "curdir", "folds", "help", "tabpages", "winsize" }

-- Names of the files with unsaved changes, and whether something runs in a terminal (more than
-- its shell).
local function in_the_way()
  local unsaved, running = {}, false
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.bo[buf].buftype == "terminal" then
      local ok, pid = pcall(vim.fn.jobpid, vim.bo[buf].channel)
      running = running or ok and #vim.api.nvim_get_proc_children(pid) > 0
    elseif vim.bo[buf].buftype == "" and vim.bo[buf].modified then
      local name = vim.api.nvim_buf_get_name(buf)
      unsaved[#unsaved + 1] = name ~= "" and vim.fs.basename(name) or "a file with no name"
    end
  end
  return unsaved, running
end

return function()
  local unsaved, running = in_the_way()
  if #unsaved > 0 then
    vim.notify("Not reloaded, unsaved changes: " .. table.concat(unsaved, ", ") .. " (:wa saves all)", vim.log.levels.WARN)
    return
  elseif running then
    vim.notify("Not reloaded, a program is still running in the terminal", vim.log.levels.WARN)
    return
  end

  require("config.editor_window").focus()
  local explorer = false
  for _, win in ipairs(vim.api.nvim_list_wins()) do
    if vim.api.nvim_win_is_valid(win) then
      local buf = vim.api.nvim_win_get_buf(win)
      explorer = explorer or vim.bo[buf].filetype == "neo-tree"
      -- (fails for the last window, which stays)
      if not vim.tbl_contains({ "", "help" }, vim.bo[buf].buftype) then pcall(vim.api.nvim_win_close, win, true) end
    end
  end
  -- (! is for shells in terminals: nothing is unsaved)
  -- (required, as its command isn't there until it's loaded)
  vim.cmd("restart +qall! " .. (explorer and "lua require('neo-tree.command').execute({ action = 'show' })" or ""))
end
