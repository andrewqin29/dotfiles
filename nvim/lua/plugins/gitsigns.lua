return {
  "lewis6991/gitsigns.nvim",
  event = { "BufReadPre", "BufNewFile" },
  opts = {
    signs = {
      add          = { text = "│" },
      change       = { text = "│" },
      delete       = { text = "│" },
      topdelete    = { text = "│" },
      changedelete = { text = "│" },
      untracked    = { text = "│" },
    },
    on_attach = function(bufnr)
      local gs = package.loaded.gitsigns
      vim.keymap.set("n", "<leader>hp", gs.preview_hunk, { buffer = bufnr })
      vim.keymap.set("n", "<leader>hs", gs.stage_hunk, { buffer = bufnr })
      vim.keymap.set("n", "<leader>hu", gs.undo_stage_hunk, { buffer = bufnr })
      vim.keymap.set("n", "<leader>hr", gs.reset_hunk, { buffer = bufnr })
    end,
  },
  config = function(_, opts)
    -- colors: green add, light yellow change, red delete
    vim.api.nvim_set_hl(0, "GitSignsAdd",    { fg = "#3fb950" })
    vim.api.nvim_set_hl(0, "GitSignsChange", { fg = "#ffe066" })
    vim.api.nvim_set_hl(0, "GitSignsDelete", { fg = "#f85149" })
    require("gitsigns").setup(opts)
  end,
}
