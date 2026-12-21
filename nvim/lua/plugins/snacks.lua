-- Images in markdown (typeset LaTeX, diagrams, pictures) through Ghostty;
-- notedown sets up how they look. Also behind config/float_term.lua and
-- config/close_buffer.lua.
return {
  "folke/snacks.nvim",
  priority = 1000,
  lazy = false,
  opts = {
    image = { enabled = true },
  },
  config = function(_, opts)
    require("snacks").setup(opts)
    -- snacks would also draw typeset math over the source of LaTeX, Typst,
    -- HTML, and so on. Attach to markdown buffers alone.
    local doc = require("snacks.image.doc")
    local attach = doc.attach
    doc.attach = function(buf)
      if vim.bo[buf].filetype == "markdown" then return attach(buf) end
    end
  end,
}
