-- leader
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Machine-specific PATH and clipboard providers, before plugins load.
require("config.platform")

-- Bootstrap the same lazy.nvim revision recorded in the lockfile.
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
require("lazy").setup({ spec = { { import = "plugins" } },
  change_detection = { notify = false },
})

-- disable swapfiles
vim.opt.swapfile = false

-- indentation
vim.opt.autoindent = true
vim.opt.expandtab = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4


-- backspace
vim.opt.backspace = {"indent", "eol", "start"}

-- search
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.incsearch = true
vim.opt.hlsearch = true
vim.keymap.set("n", "<Esc>", function()
  vim.cmd("nohlsearch")
  -- close any floating window (LSP hover, signature help) in this tab, but not
  -- the one you're in or markdown reading mode's column and backdrop
  -- (notedown's reading mode)
  local current = vim.api.nvim_get_current_win()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local ft = vim.bo[vim.api.nvim_win_get_buf(win)].filetype
    if vim.api.nvim_win_get_config(win).relative ~= "" and win ~= current
        and not vim.w[win].notedown_reading and ft ~= "snacks_win_backdrop" then
      vim.api.nvim_win_close(win, true)
    end
  end
end)

-- buffers and undo
vim.opt.hidden = true
vim.opt.undofile = true

-- number and scrolling
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.scrolloff = 20
vim.opt.sidescrolloff = 10

-- nicer nav stuff
vim.keymap.set("n", "j", "gj")
vim.keymap.set("n", "k", "gk")
vim.keymap.set("x", "j", "gj")
vim.keymap.set("x", "k", "gk")
vim.keymap.set("x", "<", "<gv")
vim.keymap.set("x", ">", ">gv")

-- window navigation without Ctrl-w prefix
vim.keymap.set("n", "<C-h>", "<C-w>h")
vim.keymap.set("n", "<C-j>", "<C-w>j")
vim.keymap.set("n", "<C-k>", "<C-w>k")
vim.keymap.set("n", "<C-l>", "<C-w>l")

-- timeouts
vim.opt.timeout = true
vim.opt.timeoutlen = 300
vim.opt.ttimeout = true
vim.opt.ttimeoutlen = 10

-- cursor
vim.opt.guicursor = "n-v-c:block,i-ci-ve:ver25,r-cr:hor20,o:hor50"

-- clipboard
vim.opt.clipboard = "unnamedplus"
-- SUPER + C copies the visual selection. It arrives as Ctrl+Shift+C, which Ghostty
-- passes on when it has no selection of its own (see ~/.config/ghostty/config).
vim.keymap.set("x", "<C-S-c>", '"+y', { desc = "Copy selection to clipboard" })

-- nofold
vim.opt.foldenable = false

-- no tildes on the empty lines past the end of a buffer, and no dashes filling
-- the lines a diff shows only on the other side
vim.opt.fillchars:append({ eob = " ", diff = " " })

-- No command line row until you type : or /. Messages show in a small window
-- that disappears after a few seconds instead of taking a row (g< shows the
-- full message history). ui2 is experimental in nvim 0.12; delete these lines
-- to go back to the usual command line.
vim.opt.cmdheight = 0
require("vim._core.ui2").enable({ msg = { targets = "msg" } })
