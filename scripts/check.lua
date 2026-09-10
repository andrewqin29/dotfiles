local ok, err = xpcall(function()
  require("lazy").load({ plugins = { "telescope.nvim", "neo-tree.nvim", "lazygit.nvim", "lualine.nvim", "bufferline.nvim", "nvim-lspconfig", "gitsigns.nvim", "indent-blankline.nvim", "nvim-autopairs" } })
  for _, command in ipairs({ "Telescope", "Neotree", "LazyGit" }) do
    assert(vim.fn.exists(":" .. command) == 2, "Command missing: " .. command)
  end
  local snippets = { rust = "fn main() {}", c = "int main(void) { return 0; }", cpp = "int main() { return 0; }", python = "x = 1", lua = "local x = 1" }
  for ft, line in pairs(snippets) do
    vim.cmd("enew!")
    vim.api.nvim_buf_set_lines(0, 0, -1, false, { line })
    vim.bo.filetype = ft
    assert(vim.treesitter.highlighter.active[vim.api.nvim_get_current_buf()], "Highlighting inactive: " .. ft)
    assert(vim.treesitter.get_parser():parse()[1], "Parse failed: " .. ft)
  end
  for _, server in ipairs({ "rust_analyzer", "clangd", "pyright" }) do
    assert(vim.lsp.is_enabled(server), "LSP not enabled: " .. server)
  end
  print("Plugin commands, LSP configuration, and Treesitter highlighting passed.")
end, debug.traceback)
if not ok then io.stderr:write(err .. "\n"); vim.cmd("cquit 1") end
vim.cmd("qa!")
