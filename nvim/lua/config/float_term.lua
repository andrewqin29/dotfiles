-- A floating terminal that keeps its shell while hidden.
local M = {}

-- Marks the terminal as ours. bash/bashrc also reads it, to skip fastfetch.
local ENV = { NVIM_FLOAT_TERM = "1" }

-- The side lines sit on the outer edge of cells coloured like the terminal, which
-- gives the text a small margin. Cells are twice as tall as they are wide, so the
-- top and bottom lines touch the terminal; the row spacing is margin enough there.
local LINE, SIDE = "FloatTermBorder", "FloatTermSide"
local TOP, BOTTOM = { "⎽", LINE }, { "⎺", LINE }
local BORDER = { TOP, TOP, TOP, { "▕", SIDE }, BOTTOM, BOTTOM, BOTTOM, { "▏", SIDE } }

function M.toggle()
  local bg = vim.api.nvim_get_hl(0, { name = "NormalFloat", link = false }).bg
  vim.api.nvim_set_hl(0, LINE, { fg = "#ffffff" })
  vim.api.nvim_set_hl(0, SIDE, { fg = "#ffffff", bg = bg })
  Snacks.terminal.toggle(nil, {
    env = ENV,
    win = {
      position = "float",
      width = 0.70,
      height = 0.65,
      border = BORDER,
      keys = {
        term_normal = false,
        ["<Esc><Esc>"] = { "hide", mode = "t", desc = "Hide terminal" },
      },
    },
  })
end

-- :wqa checks for running jobs before Snacks finishes closing hidden terminals.
vim.api.nvim_create_autocmd("ExitPre", {
  callback = function()
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      local term = vim.api.nvim_buf_is_valid(buf) and vim.b[buf].snacks_terminal
      if term and term.env and term.env.NVIM_FLOAT_TERM == ENV.NVIM_FLOAT_TERM then
        vim.api.nvim_buf_delete(buf, { force = true })
      end
    end
  end,
})

return M
