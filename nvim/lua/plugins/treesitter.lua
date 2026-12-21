local parsers = {
  "rust", "c", "cpp", "python", "lua", "vim", "vimdoc", "query",
  "bash", "markdown", "markdown_inline", "json", "yaml", "toml", "java", "ocaml",
}

return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    local ts = require("nvim-treesitter")
    ts.setup({})
    local installed = ts.get_installed()
    local missing = vim.tbl_filter(function(lang)
      return not vim.list_contains(installed, lang)
    end, parsers)
    if #missing > 0 then ts.install(missing) end

    vim.api.nvim_create_autocmd("FileType", {
      group = vim.api.nvim_create_augroup("DotfilesTreesitter", { clear = true }),
      callback = function(args)
        -- Plugin UIs such as Neo-tree have filetypes that aren't languages.
        local filetype = vim.bo[args.buf].filetype
        if vim.bo[args.buf].buftype ~= "" or filetype == "" then return end
        local lang = vim.treesitter.language.get_lang(filetype)
        if not lang then return end
        -- add() returns nil when there's no parser, and may also throw.
        local ok, added = pcall(vim.treesitter.language.add, lang)
        if ok and added then
          vim.treesitter.start(args.buf, lang)
          -- Keep ocp-indent (or the built-in OCaml indenter) for OCaml.
          if lang ~= "ocaml" and vim.treesitter.query.get(lang, "indents") then
            vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end
      end,
    })
  end,
}
