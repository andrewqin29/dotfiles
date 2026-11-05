return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    local ts = require("nvim-treesitter")
    ts.setup({})
    -- Install any parsers from config/parsers.lua missing on this machine.
    local installed = ts.get_installed()
    local missing = vim.tbl_filter(function(lang)
      return not vim.list_contains(installed, lang)
    end, require("config.parsers"))
    if #missing > 0 then ts.install(missing) end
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
        if not lang then return end
        -- language.add() returns nil (it does not throw) when no parser exists,
        -- so pcall's status alone does not mean the parser loaded.
        local ok, added = pcall(vim.treesitter.language.add, lang)
        if ok and added then
          vim.treesitter.start(args.buf, lang)
          if vim.treesitter.query.get(lang, "indents") then
            vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end
      end,
    })
  end,
}
