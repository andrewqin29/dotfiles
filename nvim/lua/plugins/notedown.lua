-- Markdown notes: notedown (~/dev/notedown, github.com/andrewqin29/notedown),
-- which renders my note format (>> blocks, justified text, typeset math,
-- heading images, reading mode...). Loaded at startup, not on the first
-- markdown file, since it sets up how nvim-treesitter highlights markdown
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
