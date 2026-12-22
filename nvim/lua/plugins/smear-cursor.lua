return {
  "sphamba/smear-cursor.nvim",
  opts = {
    cursor_color = "#FFE082", -- light gold
    smear_insert_mode = false, -- block-cursor smearing only; thin bar flickers
    -- Notes can have a theme with a page of another color, which the trail flashes on.
    filetypes_disabled = { "notedown", "notedown_help", "notedown_toc", "notedown_themes", "notedown_export" },
  },
}
