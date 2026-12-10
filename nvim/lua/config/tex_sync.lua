-- On :w in a TeX buffer, scroll Zathura to the line under the cursor. This is
-- a synctex forward search; Zathura centres the match and highlights it.
--
-- A changed file must be rebuilt first (new PDF and .synctex.gz), so its jump
-- waits for VimTeX's compile-success event. Saving an unchanged file triggers
-- no rebuild, so that jump happens right away.
local M = {}

local pending -- { buf, line, col } from the last save awaiting a compile

local function pdf_for(buf)
  return vim.api.nvim_buf_call(buf, function()
    if vim.fn.exists("*b:vimtex.compiler.get_file") == 0 then
      return ""
    end
    return vim.fn.fnamemodify(vim.fn.eval("b:vimtex.compiler.get_file('pdf')"), ":p")
  end)
end

-- Talks to Zathura over D-Bus: finds each instance showing the PDF, scrolls it
-- to the line, then runs Zathura's :nohlsearch to clear the highlight the jump
-- leaves on the matched lines (/ search highlights are unaffected). If no
-- instance has the PDF open it does nothing, so a closed viewer stays closed.
local forward_search = [[
pdf=$1 tex=$2 line=$3 col=$4
for name in $(busctl --user list --no-legend | awk '$1 ~ /^org\.pwmt\.zathura\.PID-/ { print $1 }'); do
  file=$(busctl --user get-property "$name" /org/pwmt/zathura org.pwmt.zathura filename)
  [ "$file" = "s \"$pdf\"" ] || continue
  busctl --user call "$name" /org/pwmt/zathura org.pwmt.zathura SynctexView suu "$tex" "$line" "$col" >/dev/null
  busctl --user call "$name" /org/pwmt/zathura org.pwmt.zathura ExecuteCommand s nohlsearch >/dev/null
done
]]

local function jump(pos)
  if not vim.api.nvim_buf_is_valid(pos.buf) then
    return
  end
  -- Zathura reports the PDF's resolved absolute path.
  local pdf = vim.uv.fs_realpath(pdf_for(pos.buf))
  if not pdf then
    return
  end
  local tex = vim.api.nvim_buf_get_name(pos.buf)
  vim.system({ "sh", "-c", forward_search, "sh", pdf, tex, tostring(pos.line), tostring(pos.col) })
end

function M.attach(buf)
  local was_modified = false
  -- Registered before the latexindent BufWritePre, so this sees the buffer as
  -- the user left it, not as reformatted.
  vim.api.nvim_create_autocmd("BufWritePre", {
    buffer = buf,
    callback = function()
      was_modified = vim.bo[buf].modified
    end,
  })
  vim.api.nvim_create_autocmd("BufWritePost", {
    buffer = buf,
    callback = function()
      local win = vim.fn.bufwinid(buf)
      if win == -1 then
        return -- e.g. :wall writing a hidden buffer
      end
      local cursor = vim.api.nvim_win_get_cursor(win)
      local pos = { buf = buf, line = cursor[1], col = cursor[2] + 1 }
      if was_modified then
        pending = pos
      else
        pending = nil
        jump(pos)
      end
    end,
  })
end

function M.on_compile_success()
  if pending then
    local pos = pending
    pending = nil
    jump(pos)
  end
end

return M
