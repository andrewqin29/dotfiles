-- Renders my markdown note format (>> blocks, typeset math, reading mode...).
-- Loaded at startup, since it sets up how nvim-treesitter highlights markdown
-- before any file opens.
local dir = "~/Dev/notedown"
if not vim.uv.fs_stat(vim.fs.normalize(dir)) then dir = "~/dev/notedown" end -- not renamed on every computer yet

return {
  dir = dir,
  name = "notedown",
  lazy = false,
  dependencies = {
    "nvim-treesitter/nvim-treesitter",
    "nvim-tree/nvim-web-devicons",
    "folke/snacks.nvim",
  },
}
