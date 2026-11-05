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
    fuzzy = { implementation = "prefer_rust" },
    keymap = {
      preset = "default",
      -- accept the top (or currently selected) suggestion; otherwise jump snippet / insert a normal tab
      ["<Tab>"] = { "select_and_accept", "snippet_forward", "fallback" },
    },
    sources = {
      default = { "lsp", "path", "snippets", "buffer" },
    },
    snippets = { preset = "luasnip" },
  },
}
