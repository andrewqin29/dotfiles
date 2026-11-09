-- snacks.nvim, for its image module only: images in markdown (typeset LaTeX,
-- mermaid diagrams, headings, pictures) through Ghostty's support for kitty's
-- graphics protocol. The notedown plugin (plugins/notedown.lua) sets up
-- how they look.
return {
  "folke/snacks.nvim",
  priority = 1000,
  lazy = false,
  opts = {
    image = { enabled = true },
  },
  config = function(_, opts)
    require("snacks").setup(opts)
    -- snacks renders images in every filetype with a tree-sitter images query
    -- (latex, typst, html, ...), drawing typeset math over the source. Only
    -- markdown should get them, so attach to markdown buffers alone.
    local doc = require("snacks.image.doc")
    local attach = doc.attach
    doc.attach = function(buf)
      if vim.bo[buf].filetype == "markdown" then return attach(buf) end
    end
  end,
}
