-- In TeX buffers, pressing Enter right after \[, $$ or \begin{env} adds the
-- matching closer on its own line and leaves the cursor on an indented line
-- in between:
--
--   \[            \begin{align*}
--       |             |
--   \]            \end{align*}
--
-- Any other Enter is handled as before (nvim-autopairs, else a plain newline).
local M = {}

-- Closer for the opener left of the cursor, or nil when Enter should act as usual.
local function current_closer()
  local col = vim.api.nvim_win_get_cursor(0)[2]
  local line = vim.api.nvim_get_current_line()
  if line:sub(col + 1):match("%S") then
    return nil
  end

  local before = vim.trim(line:sub(1, col))
  if before:match("\\%[$") then
    return "\\]"
  end
  -- Only a line that is just $$ opens a block; otherwise it may be a closer.
  if before == "$$" then
    return "$$"
  end
  -- The last \begin{env} on the line, possibly followed by arguments such as
  -- {2} or [label=(\alph*)], and not already closed on the same line.
  local name, rest
  for n, r in before:gmatch("\\begin{([^}]+)}(.*)") do
    name, rest = n, r
  end
  if name and (rest == "" or rest:match("^[%[{]")) and not rest:find("\\end{", 1, true) then
    return "\\end{" .. name .. "}"
  end
end

-- Expression mapping: either run expand() or fall back to autopairs' Enter.
-- (Returning keys keeps them in order with anything typed after Enter.)
function M.enter()
  if current_closer() then
    return vim.keycode("<Cmd>lua require('config.tex_autoclose').expand()<CR>")
  end
  local ok, npairs = pcall(require, "nvim-autopairs")
  return ok and npairs.autopairs_cr() or vim.keycode("<CR>")
end

function M.expand()
  local closer = current_closer()
  if not closer then
    return
  end
  local row, col = unpack(vim.api.nvim_win_get_cursor(0))
  local line = vim.api.nvim_get_current_line()
  local indent = line:match("^%s*")
  local inner = indent .. (vim.bo.expandtab and string.rep(" ", vim.fn.shiftwidth()) or "\t")

  local new = { line:sub(1, col), inner }
  -- Don't add a second closer if it's already on the next line at this indent.
  if vim.api.nvim_buf_get_lines(0, row, row + 1, false)[1] ~= indent .. closer then
    table.insert(new, indent .. closer)
  end

  vim.api.nvim_buf_set_lines(0, row - 1, row, false, new)
  vim.api.nvim_win_set_cursor(0, { row + 1, #inner })
end

function M.attach(buf)
  vim.keymap.set("i", "<CR>", M.enter, {
    buffer = buf,
    expr = true,
    replace_keycodes = false, -- autopairs already returns raw key codes
    desc = "Close \\[, $$ and \\begin{} on Enter",
  })
end

return M
