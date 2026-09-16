return {
  "rose-pine/neovim",
  name = "rose-pine",
  lazy = false,
  priority = 1000,
  config = function()
    require("rose-pine").setup({
      -- Keep code text visually uniform across terminals and platforms.
      styles = {
        bold = false,
        italic = false,
      },
      before_highlight = function(_, highlight)
        highlight.bold = false
        highlight.italic = false
      end,
    })
    vim.cmd.colorscheme("rose-pine")
  end,
}
