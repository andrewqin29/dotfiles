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

-- Closer for an opener at the end of `before` (text left of the cursor),
-- or nil when the line does not end with one.
local function closer_for(before)
  local trimmed = vim.trim(before)
  if trimmed:match("\\%[$") then
    return "\\]"
  end
  -- Only a line that is just $$ opens a block; otherwise it may be a closer.
  if trimmed == "$$" then
    return "$$"
  end
  -- The last \begin{env} on the line, possibly followed by arguments such as
  -- {2} or [label=(\alph*)], and not already closed on the same line.
  local name, rest
  for n, r in trimmed:gmatch("\\begin{([^}]+)}(.*)") do
    name, rest = n, r
  end
  if name and (rest == "" or rest:match("^[%[{]")) and not rest:find("\\end{", 1, true) then
    return "\\end{" .. name .. "}"
  end
end

-- Closer for the cursor position, or nil when Enter should act as usual.
local function current_closer()
  local col = vim.api.nvim_win_get_cursor(0)[2]
  local line = vim.api.nvim_get_current_line()
  local before, after = line:sub(1, col), line:sub(col + 1)
  return after:match("^%s*$") and closer_for(before)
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
  local before = line:sub(1, col)

  local indent = line:match("^%s*")
  local unit = vim.bo.expandtab and string.rep(" ", vim.fn.shiftwidth()) or "\t"
  local inner = indent .. unit

  -- If the closer is already on the next line at this indent, don't add a
  -- second one; just open an indented line between them.
  local next_line = vim.api.nvim_buf_get_lines(0, row, row + 1, false)[1]
  local new = { inner }
  if not (next_line and next_line == indent .. closer) then
    table.insert(new, indent .. closer)
  end

  vim.api.nvim_buf_set_lines(0, row - 1, row, false, { before })
  vim.api.nvim_buf_set_lines(0, row, row, false, new)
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
