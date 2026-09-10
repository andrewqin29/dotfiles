return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    require("nvim-treesitter").setup({})
    -- Parsers listed in config/parsers.lua can be installed with :TSInstall.
    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("DotfilesTreesitter", { clear = true }),
      callback = function(args)
        -- Plugin UIs such as Neo-tree use synthetic, non-file buffers. Their
        -- filetype is not a parsable programming language, so do not ask
        -- Treesitter to create a parser for those buffers.
        if vim.bo[args.buf].buftype ~= "" or vim.bo[args.buf].filetype == "" then
          return
        end
        local lang = vim.treesitter.language.get_lang(vim.bo[args.buf].filetype)
        if lang and pcall(vim.treesitter.language.add, lang) then
          vim.treesitter.start(args.buf, lang)
          if vim.treesitter.query.get(lang, "indents") then
            vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end
      end,
    })
  end,
}
