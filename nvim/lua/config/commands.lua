-- Commands of my own, and the lowercase names they're typed as. Neovim only
-- allows user commands that start with a capital.
--   :rall old new   replace every match in the file, literally and case-sensitively
--   :reach old new  the same, confirming each one
--   :term           toggle the floating terminal
--   :err            focus the diagnostics panel
--   :reload         start Neovim again in place, with the same files open
--   :e, :e!         reload the file as usual, and the file explorer with it

local function replace_command(name, extra_flags)
  local alias = name:lower()
  vim.api.nvim_create_user_command(name, function(opts)
    if #opts.fargs ~= 2 then
      vim.notify(("Usage: :%s old new"):format(alias), vim.log.levels.ERROR)
      return
    end
    local old = vim.fn.escape(opts.fargs[1], [[\/]])
    local new = vim.fn.escape(opts.fargs[2], [[\/&~]])
    -- With 'gdefault' set, the g flag would mean the opposite.
    local flags = (vim.o.gdefault and "" or "g") .. extra_flags
    vim.cmd(([[%%s/\V\C%s/%s/%s]]):format(old, new, flags))
  end, { nargs = "+" })

  -- These take arguments, so expand the name as it's typed, at the start of a
  -- command only.
  vim.keymap.set("ca", alias, function()
    local at_start = vim.fn.getcmdtype() == ":" and vim.fn.getcmdline() == alias
    return at_start and name or alias
  end, { expr = true })
end
replace_command("Rall", "")
replace_command("Reach", "c")

vim.api.nvim_create_user_command("FloatTerm", function() require("config.float_term").toggle() end, {})
vim.api.nvim_create_user_command("Reload", require("config.reload").reload, {})
vim.api.nvim_create_user_command("Diagnostics", function() require("config.diagnostics").focus() end, {})

local function refresh_explorer()
  if package.loaded["neo-tree"] then require("neo-tree.sources.manager").refresh("filesystem") end
end

-- Expanded only when typed bare, so `:term htop` is still Neovim's own. Notedown
-- maps Enter the same way; everything else goes on to it.
local bare_aliases = { term = "FloatTerm", err = "Diagnostics", reload = "Reload" }
local reloads = { e = true, ["e!"] = true, edit = true, ["edit!"] = true }
local notedown_enter = vim.fn.maparg("<CR>", "c", false, true).callback
vim.keymap.set("c", "<CR>", function()
  local typed = vim.fn.getcmdtype() == ":" and vim.fn.getcmdline()
  if bare_aliases[typed] then return "<C-u>" .. bare_aliases[typed] .. "<CR>" end
  if reloads[typed] then
    vim.schedule(refresh_explorer)
    -- The explorer has no file of its own to reload.
    if vim.bo.filetype == "neo-tree" then return "<C-u><CR>" end
  end
  return notedown_enter and notedown_enter() or "<CR>"
end, { expr = true })
