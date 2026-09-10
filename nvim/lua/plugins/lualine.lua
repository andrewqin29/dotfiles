return {
  "nvim-lualine/lualine.nvim",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  event = "VeryLazy",
  opts = {
    options = {
      theme = "rose-pine",                    -- matches colorscheme
      globalstatus = true,                    -- one statusline across all windows
      component_separators = { left = " ", right = " " },
      section_separators = { left = " ", right = " " },
    },
    sections = {
      lualine_a = { "mode" },
      lualine_b = { "branch", "diff" },
      lualine_c = { "filename" },
      lualine_x = { "diagnostics", "lsp_status" },
      lualine_y = { "progress" },
      lualine_z = { "location" },
    },
  },
}
