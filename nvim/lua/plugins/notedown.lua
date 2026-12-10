-- Renders my markdown note format (>> blocks, typeset math, reading mode...).
-- Loaded at startup, since it sets up how nvim-treesitter highlights markdown
-- before any file opens.
return {
  dir = "~/dev/notedown",
  name = "notedown",
  lazy = false,
  dependencies = {
    "nvim-treesitter/nvim-treesitter",
    "nvim-tree/nvim-web-devicons",
    "folke/snacks.nvim",
  },
}
