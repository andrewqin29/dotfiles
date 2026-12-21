local editor_window = require("config.editor_window")

local function close_from_tree()
  editor_window.focus()
  vim.cmd("Neotree close")
end

return {
  "nvim-neo-tree/neo-tree.nvim",
  branch = "v3.x",
  dependencies = {
    "nvim-lua/plenary.nvim",
    "MunifTanjim/nui.nvim",
    "nvim-tree/nvim-web-devicons",
  },
  keys = {
    {
      "<leader>e",
      function()
        if vim.bo.filetype == "neo-tree" then close_from_tree() else vim.cmd("Neotree toggle") end
      end,
      desc = "Toggle file explorer",
    },
    {
      "<leader>o",
      function()
        if vim.bo.filetype == "neo-tree" then editor_window.focus() else vim.cmd("Neotree focus") end
      end,
      desc = "Jump between file explorer and editor",
    },
  },
  opts = {
    window = {
      mappings = {
        ["q"] = { close_from_tree, desc = "close_window" },
      },
    },
    filesystem = {
      window = {
        mappings = {
          ["-"] = "navigate_up",
        },
      },
    },
  },
}
