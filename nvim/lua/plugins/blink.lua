return {
  "saghen/blink.cmp",
  version = "1.*",
  dependencies = {
    "L3MON4D3/LuaSnip",
    {
      "rafamadriz/friendly-snippets",
      config = function()
        require("luasnip.loaders.from_vscode").lazy_load()
      end,
    },
  },
  opts = {
    -- No completion popup while writing LaTeX. The rest is blink's own default.
    enabled = function()
      return not vim.tbl_contains({ "tex", "plaintex", "bib" }, vim.bo.filetype)
        and vim.bo.buftype ~= "prompt"
        and vim.b.completion ~= false
    end,
    fuzzy = { implementation = "prefer_rust" },
    keymap = {
      -- accept the selected suggestion, else jump to the next snippet field, else a normal tab
      ["<Tab>"] = { "select_and_accept", "snippet_forward", "fallback" },
    },
    snippets = { preset = "luasnip" },
  },
}
