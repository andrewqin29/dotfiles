return {
  "akinsho/bufferline.nvim",
  event = "VeryLazy",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  opts = {
    options = {
      diagnostics = "nvim_lsp",  -- show LSP errors on the tab
      offsets = {
        { filetype = "neo-tree", text = "File Explorer", highlight = "Directory", separator = true },
      },
    },
  },
}