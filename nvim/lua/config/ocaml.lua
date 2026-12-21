-- Prefer the active switch's ocp-indent plugin over the bundled OCaml indenter.
local ocp = vim.fn.exepath("ocp-indent")
if ocp ~= "" then
  local prefix = vim.fs.dirname(vim.fs.dirname(ocp))
  local runtime = vim.fs.joinpath(prefix, "share", "ocp-indent", "vim")
  if vim.fn.filereadable(runtime .. "/indent/ocaml.vim") == 1 then
    vim.opt.rtp:prepend(runtime)
  end
end

vim.api.nvim_create_autocmd("FileType", {
  pattern = "ocaml",
  callback = function(args)
    local bo = vim.bo[args.buf]
    bo.shiftwidth, bo.softtabstop, bo.tabstop = 2, 2, 2
  end,
})
