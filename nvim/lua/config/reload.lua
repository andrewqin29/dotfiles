-- :reload: start Neovim again in place, for changes to the config, plugins or Neovim itself,
-- with the same files, splits, tabs and cursor. It's Neovim's own :restart, which keeps those
-- in a session. Panels aren't files, so they're closed for it; the file explorer comes back.
-- A note stays in the mode it's in (:read, :raw or :live).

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

local M = {}

-- Shows a note in its mode again (nil is the normal one), after the plugins that load last (on
-- VeryLazy), as the tab bar would show itself again.
function M.show_note(mode)
  local function run() vim.schedule(function() require("notedown.reading").show(mode) end) end
  if vim.g.did_very_lazy then return run() end
  vim.api.nvim_create_autocmd("User", { pattern = "VeryLazy", once = true, callback = run })
end

function M.reload()
  local unsaved, running = in_the_way()
  if #unsaved > 0 then
    vim.notify("Not reloaded, unsaved changes: " .. table.concat(unsaved, ", ") .. " (:wa saves all)", vim.log.levels.WARN)
    return
  elseif running then
    vim.notify("Not reloaded, a program is still running in the terminal", vim.log.levels.WARN)
    return
  end

  -- What to run afterwards.
  local after = {}
  local ok, reading = pcall(require, "notedown.reading")
  local mode, note
  if ok and reading.show then mode, note = reading.command() end
  if mode or ok and reading.show and vim.bo.filetype == "notedown" then
    after[1] = ("require('config.reload').show_note(%s)"):format(mode and ("%q"):format(mode) or "nil")
  end

  require("config.editor_window").focus()
  if note then vim.api.nvim_set_current_win(note) end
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
  if explorer then after[#after + 1] = "require('neo-tree.command').execute({ action = 'show' })" end
  vim.cmd("restart +qall! " .. (#after > 0 and "lua " .. table.concat(after, " ") or ""))
end

return M
