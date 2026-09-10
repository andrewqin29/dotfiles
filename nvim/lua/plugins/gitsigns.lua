return {
  "lewis6991/gitsigns.nvim",
  event = { "BufReadPre", "BufNewFile" },
  opts = {
    signs = {
      add          = { text = "│", hl = "GitSignsAdd" },
      change       = { text = "│", hl = "GitSignsChange" },
      delete       = { text = "│", hl = "GitSignsDelete" },
      topdelete    = { text = "│", hl = "GitSignsDelete" },
      changedelete = { text = "│", hl = "GitSignsChange" },
      untracked    = { text = "│", hl = "GitSignsAdd" },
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
