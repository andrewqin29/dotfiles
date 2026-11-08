-- LaTeX workflow: VimTeX compiles with latexmk and shows the PDF in Zathura.
return {
  "lervag/vimtex",
  lazy = false, -- lazy-loading would break inverse search from the PDF viewer
  init = function()
    -- zathura_simple skips xdotool, which doesn't work on Wayland.
    vim.g.vimtex_view_method = "zathura_simple"
    -- Keep K for LSP hover.
    vim.g.vimtex_mappings_disable = { n = { "K" } }
    -- Only open the quickfix window for errors, not warnings.
    vim.g.vimtex_quickfix_open_on_warning = 0
  end,
}
