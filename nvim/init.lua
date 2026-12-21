vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Machine-specific PATH and clipboard providers, before plugins load.
require("config.platform")

-- Bootstrap the lazy.nvim revision recorded in the lockfile.
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  local output = vim.fn.system({ "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git", lazypath })
  if vim.v.shell_error ~= 0 then error("Could not install lazy.nvim:\n" .. output) end
  local lock = vim.json.decode(table.concat(vim.fn.readfile(vim.fn.stdpath("config") .. "/lazy-lock.json"), "\n"))
  output = vim.fn.system({ "git", "-C", lazypath, "checkout", lock["lazy.nvim"].commit })
  if vim.v.shell_error ~= 0 then error("Could not restore lazy.nvim:\n" .. output) end
end
vim.opt.rtp:prepend(lazypath)
require("lazy").setup({
  spec = { { import = "plugins" } },
  change_detection = { notify = false },
})

vim.opt.swapfile = false
vim.opt.undofile = true

-- indentation
vim.opt.expandtab = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4

require("config.ocaml")

-- search
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.keymap.set("n", "<Esc>", function()
  vim.cmd("nohlsearch")
  -- Close floating windows (LSP hover, signature help) in this tab, but not
  -- the current one or notedown's reading mode.
  local current = vim.api.nvim_get_current_win()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local ft = vim.bo[vim.api.nvim_win_get_buf(win)].filetype
    if vim.api.nvim_win_get_config(win).relative ~= "" and win ~= current
        and not vim.w[win].notedown_reading and ft ~= "snacks_win_backdrop" then
      vim.api.nvim_win_close(win, true)
    end
  end
end)

-- number and scrolling
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.scrolloff = 20
vim.opt.sidescrolloff = 10

-- nicer nav stuff
vim.keymap.set("n", "U", "<C-r>", { desc = "Redo" })
vim.keymap.set({ "n", "x" }, "j", "gj")
vim.keymap.set({ "n", "x" }, "k", "gk")
vim.keymap.set("x", "<", "<gv")
vim.keymap.set("x", ">", ">gv")

-- Hyprland forwards Super+W to Neovim (see hypr/bindings.lua).
vim.keymap.set({ "n", "i", "x" }, "<D-w>", require("config.close_buffer"),
  { desc = "Close current buffer or quit empty editor" })

require("config.search_repeat")
require("config.commands")
vim.keymap.set("n", "<leader>q", "<Cmd>Diagnostics<CR>", { desc = "Jump between diagnostics and editor" })

-- window navigation without Ctrl-w prefix
for _, key in ipairs({ "h", "j", "k", "l" }) do
  vim.keymap.set("n", "<C-" .. key .. ">", "<C-w>" .. key)
end

-- timeouts
vim.opt.timeoutlen = 300
vim.opt.ttimeoutlen = 10

-- clipboard
vim.opt.clipboard = "unnamedplus"
-- SUPER + C arrives as Ctrl+Shift+C when Ghostty has no selection of its own
-- (see ghostty/config).
vim.keymap.set("x", "<C-S-c>", '"+y', { desc = "Copy selection to clipboard" })

-- appearance
vim.opt.guicursor = "n-v-c:block,i-ci-ve-t:ver25,r-cr:hor20,o:hor50"
vim.opt.foldenable = false
-- no tildes past the end of a buffer, and no dashes in a diff's missing lines
vim.opt.fillchars:append({ eob = " ", diff = " " })

-- No command line row until you type : or /. Messages show in a small window
-- for a few seconds instead (g< shows them all). ui2 is experimental in nvim
-- 0.12; delete these lines to go back to the usual command line.
vim.opt.cmdheight = 0
require("vim._core.ui2").enable({ msg = { targets = "msg" } })
