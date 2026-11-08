local colors = require("config.starry_night")

-- Every mode shares the same middle sections; only the mode pill changes color.
local function mode_colors(bg, fg)
  return {
    a = { bg = bg, fg = fg or colors.black, gui = "bold" },
    b = { bg = colors.night, fg = colors.moon },
    c = { bg = colors.midnight, fg = colors.pale },
  }
end

return {
  "nvim-lualine/lualine.nvim",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  event = "VeryLazy",
  opts = {
    options = {
      theme = {
        normal = mode_colors(colors.gold),
        insert = mode_colors(colors.swirl),
        visual = mode_colors(colors.moon),
        replace = mode_colors(colors.cypress, colors.moon),
        command = mode_colors(colors.pale),
        inactive = mode_colors(colors.midnight, colors.pale),
      },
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
