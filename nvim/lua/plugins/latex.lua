-- LaTeX workflow: VimTeX compiles with latexmk and shows the PDF in Zathura.
return {
  "lervag/vimtex",
  lazy = false, -- lazy-loading would break inverse search from the PDF viewer
  init = function()
    -- zathura_simple skips xdotool, which doesn't work on Wayland.
    vim.g.vimtex_view_method = "zathura_simple"
    -- Keep K for LSP hover.
    vim.g.vimtex_mappings_disable = { n = { "K" } }
    -- Only open the quickfix window for errors, not warnings.
    vim.g.vimtex_quickfix_open_on_warning = 0

    -- Enter after \[, $$ or \begin{env} closes it (see config/tex_autoclose.lua).
    vim.api.nvim_create_autocmd("FileType", {
      pattern = "tex",
      callback = function(args)
        require("config.tex_autoclose").attach(args.buf)
        -- On :w, scroll Zathura to the cursor line (see config/tex_sync.lua).
        -- Must be attached before the formatter below.
        require("config.tex_sync").attach(args.buf)
        -- Format the whole file with latexindent (run by texlab) on every save.
        vim.api.nvim_create_autocmd("BufWritePre", {
          buffer = args.buf,
          callback = function()
            if #vim.lsp.get_clients({ bufnr = args.buf, name = "texlab" }) > 0 then
              -- latexindent is a Perl script and can take over a second.
              vim.lsp.buf.format({ bufnr = args.buf, name = "texlab", timeout_ms = 5000 })
            end
          end,
        })
      end,
    })

    -- That setting only stops the window from opening; if it is already open
    -- (e.g. from an earlier error) VimTeX fills it with warnings. After each
    -- compile, keep only errors and close the window when none remain.
    vim.api.nvim_create_autocmd("User", {
      pattern = { "VimtexEventCompileSuccess", "VimtexEventCompileFailed" },
      callback = function()
        local errors = vim.tbl_filter(function(item)
          return item.type == "E"
        end, vim.fn.getqflist())
        vim.fn.setqflist(errors, "r")
        if #errors == 0 then
          vim.cmd("cclose")
        end
      end,
    })

    vim.api.nvim_create_autocmd("User", {
      pattern = "VimtexEventCompileSuccess",
      callback = function()
        require("config.tex_sync").on_compile_success()
      end,
    })
  end,
}
