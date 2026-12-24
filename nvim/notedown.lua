-- Settings for notedown. Saving applies them. F1 lists the defaults.
return {
  -- OPENING NOTES
  -- how notes open: "normal", "raw", "read" or "live"
  mode = "live",
  -- one from :theme, which changes this too
  theme = "autumn",
  -- columns of text, centered, as with :setwidth. 0 fills the window
  width = 0,

  -- LOOKS
  -- straight right edges for paragraphs
  justify = true,
  -- the current headings, at the top of the window
  breadcrumb = true,
  -- scroll smoothly in reading mode and the live preview
  smooth_scroll = true,
  -- the font of large headings. "auto" is the terminal's
  heading_font = "auto",

  -- WRITING
  -- indent what's in blocks on each save. :autoindent on changes this too
  autoindent = true,
  -- the side of the live preview: "left" or "right"
  live_side = "left",

  -- PICTURES
  -- where :paste saves pictures, from the note's folder
  image_folder = "images",
  -- the widest a picture is if its tag has no size, in % of the text
  image_width = 80,

  -- RUNNING CODE
  -- your own commands, by language, such as python = { "uv", "run", "$FILE" }
  run = {},
  -- seconds until a program is stopped
  run_timeout = 60,
  -- outputs with more lines than this start folded
  fold_output = 15,

  -- PDFS
  -- where :export saves, from the note's folder
  export_folder = ".",
}
