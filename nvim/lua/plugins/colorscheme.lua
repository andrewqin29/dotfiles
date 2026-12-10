return {
  "rose-pine/neovim",
  name = "rose-pine",
  lazy = false,
  priority = 1000,
  config = function()
    require("rose-pine").setup({
      -- Black to match the terminal, in place of Rosé Pine's purple shades.
      -- Popups stay a little lighter so they stand out from the editor.
      palette = {
        main = {
          base = "#000000",
          surface = "#121212",
          overlay = "#262626",
        },
      },
      -- The default selection color is mixed with the background, which makes
      -- it too faint on black.
      highlight_groups = {
        Visual = { bg = "#333333", inherit = false },
        -- Clearer green and red than Rosé Pine's, still dark enough to read text on.
        DiffAdd = { bg = "#123f24", inherit = false },
        DiffDelete = { bg = "#4d1520", inherit = false },
      },
      -- No bold or italics in code (notedown sets its own for markdown).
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
