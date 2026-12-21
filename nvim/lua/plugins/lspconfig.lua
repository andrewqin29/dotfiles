return {
  "neovim/nvim-lspconfig",
  event = { "BufReadPre", "BufNewFile" },
  config = function()
    local servers = { "rust_analyzer", "clangd", "pyright", "texlab", "jdtls", "ocamllsp" }
    for _, server in ipairs(servers) do
      vim.lsp.config(server, {
        capabilities = require("blink.cmp").get_lsp_capabilities(),
      })
    end
    vim.lsp.enable(servers)

    -- Neovim 0.11+ already maps K (hover), grr (references), grn (rename),
    -- gra (code action), gri (implementation) and [d / ]d (diagnostics).
    vim.api.nvim_create_autocmd("LspAttach", {
      callback = function(args)
        local opts = { buffer = args.buf }
        vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
        vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
        vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, opts)
        vim.keymap.set("n", "<leader>d", vim.diagnostic.open_float, opts)
        local client = vim.lsp.get_client_by_id(args.data.client_id)
        if client and client.name == "ocamllsp" then
          vim.keymap.set("n", "<leader>cf", function()
            vim.lsp.buf.format({ bufnr = args.buf, name = "ocamllsp", timeout_ms = 5000 })
          end, { buffer = args.buf, desc = "Format OCaml buffer" })
        end
      end,
    })
  end,
}
