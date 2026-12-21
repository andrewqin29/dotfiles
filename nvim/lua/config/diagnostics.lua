-- A panel along the bottom listing the diagnostics of every open buffer. j/k
-- step between them, Enter goes to the source, <leader>q goes back to the editor
-- and q closes the panel.
local M = {}

local api = vim.api
local editor_window = require("config.editor_window")
local text_ns = api.nvim_create_namespace("diagnostics_panel")
local selection_ns = api.nvim_create_namespace("diagnostics_selection")

local FILETYPE = "diagnostics_panel"
local LEVELS = { "Error", "Warn", "Info", "Hint" }
local LABEL = " %-5s  "

local function is_editor(win)
  return api.nvim_win_is_valid(win) and api.nvim_win_get_config(win).relative == ""
    and vim.bo[api.nvim_win_get_buf(win)].buftype == ""
end

-- Every diagnostic in file order, those of the `first` buffer on top.
local function sorted_diagnostics(first)
  local items = vim.diagnostic.get()
  table.sort(items, function(a, b)
    if a.bufnr ~= b.bufnr then
      if a.bufnr == first or b.bufnr == first then return a.bufnr == first end
      return a.bufnr < b.bufnr
    end
    if a.lnum ~= b.lnum then return a.lnum < b.lnum end
    return a.col < b.col
  end)
  return items
end

-- "file:line:col", cut from the left to fit `limit` cells so the filename and
-- coordinates stay visible even for deeply nested files.
local function location(item, limit)
  local name = vim.fn.fnamemodify(api.nvim_buf_get_name(item.bufnr), ":~:.")
  local text = ("%s:%d:%d"):format(name ~= "" and name or "[No Name]", item.lnum + 1, item.col + 1)
  if vim.fn.strdisplaywidth(text) <= limit then return text end

  local tail = vim.fn.strcharpart(text, math.max(0, vim.fn.strchars(text) - limit + 1))
  -- Wide characters take two cells, so it may still be too long.
  while tail ~= "" and vim.fn.strdisplaywidth(tail) >= limit do
    tail = vim.fn.strcharpart(tail, 1)
  end
  return "…" .. tail
end

-- Lay the diagnostics out in columns: level, location, message. Returns
--   lines   the panel's text; a message can take several
--   starts  each diagnostic's first line
--   owner   which diagnostic each line belongs to
--   marks   { end of the level, end of the location, level highlight } for each
--   indent  the width of the first two columns
local function layout(items, win_width)
  local limit = math.min(40, math.floor(win_width / 3))
  local locations, width = {}, 0
  for i, item in ipairs(items) do
    locations[i] = location(item, limit)
    width = math.max(width, vim.fn.strdisplaywidth(locations[i]))
  end

  local view = { lines = {}, starts = {}, owner = {}, marks = {}, indent = #LABEL:format("") + width + 2 }
  for i, item in ipairs(items) do
    local level = LEVELS[item.severity]
    local label = LABEL:format(level)
    local padding = (" "):rep(width - vim.fn.strdisplaywidth(locations[i]) + 2)
    local prefix = label .. locations[i] .. padding
    view.starts[i] = #view.lines + 1
    view.marks[i] = { #label, #prefix, "Diagnostic" .. level }

    local message = item.message:gsub("\r\n?", "\n")
    for _, part in ipairs(vim.split(message, "\n", { plain = true })) do
      table.insert(view.lines, prefix .. part)
      table.insert(view.owner, i)
      prefix = (" "):rep(view.indent)
    end
  end
  if #items == 0 then view.lines[1] = " No diagnostics" end
  return view
end

-- Show a diagnostic's source, in a window that already has the file if there is
-- one, else in `preferred`, else in any editor window.
local function go_to_source(item, preferred)
  if not item or not api.nvim_buf_is_valid(item.bufnr) then return end
  local target = is_editor(preferred) and preferred or nil
  for _, win in ipairs(api.nvim_tabpage_list_wins(0)) do
    if is_editor(win) then
      target = target or win
      if api.nvim_win_get_buf(win) == item.bufnr then
        target = win
        break
      end
    end
  end
  if target then api.nvim_set_current_win(target) else vim.cmd("aboveleft new") end
  api.nvim_win_set_buf(0, item.bufnr)
  api.nvim_win_set_cursor(0, { item.lnum + 1, item.col })
  vim.cmd("normal! zvzz")
end

local function open_panel()
  local source_win, source_buf = api.nvim_get_current_win(), api.nvim_get_current_buf()
  local buf = api.nvim_create_buf(false, true)
  local win = api.nvim_open_win(buf, true, {
    split = "below", win = -1, height = math.max(3, math.floor(vim.o.lines * 0.28)),
  })
  vim.bo[buf].bufhidden = "wipe"
  vim.bo[buf].filetype = FILETYPE
  local wo = vim.wo[win]
  wo.number, wo.relativenumber, wo.signcolumn = false, false, "no"
  wo.wrap, wo.linebreak, wo.breakindent = true, true, true
  wo.cursorline, wo.winfixheight, wo.scrolloff = false, true, 1

  local items, view = {}, layout({}, 0)

  local function is_open()
    return api.nvim_win_is_valid(win) and api.nvim_win_get_buf(win) == buf
  end

  -- The diagnostic under the cursor.
  local function current()
    return view.owner[api.nvim_win_get_cursor(win)[1]] or 1
  end

  local function highlight_current()
    if not is_open() then return end
    api.nvim_buf_clear_namespace(buf, selection_ns, 0, -1)
    local index = current()
    for row, owner in ipairs(view.owner) do
      if owner == index then
        api.nvim_buf_set_extmark(buf, selection_ns, row - 1, 0, { line_hl_group = "CursorLine" })
      end
    end
  end

  local function render()
    if not is_open() then return end
    local index = current()
    local selected = items[index]
    items = sorted_diagnostics(source_buf)
    view = layout(items, api.nvim_win_get_width(win))

    -- Stay on the same diagnostic as others come and go.
    for i, item in ipairs(items) do
      if selected and selected.bufnr == item.bufnr and selected.lnum == item.lnum
        and selected.col == item.col then index = i end
    end

    vim.bo[buf].modifiable = true
    api.nvim_buf_clear_namespace(buf, text_ns, 0, -1)
    api.nvim_buf_set_lines(buf, 0, -1, false, view.lines)
    vim.bo[buf].modifiable = false
    for i, mark in ipairs(view.marks) do
      local row, label_end, location_end, level_hl = view.starts[i] - 1, unpack(mark)
      api.nvim_buf_set_extmark(buf, text_ns, row, 0, { end_col = label_end, hl_group = level_hl })
      api.nvim_buf_set_extmark(buf, text_ns, row, label_end, { end_col = location_end, hl_group = "Directory" })
    end
    wo.breakindentopt = "column:" .. view.indent
    wo.winbar = (" Diagnostics (%d)%%=[Enter] Go to source    [q] Close panel "):format(#items)
    api.nvim_win_set_cursor(win, { view.starts[math.min(index, #items)] or 1, 0 })
    highlight_current()
  end

  local function move(direction)
    return function()
      local index = math.max(1, math.min(#items, current() + direction * vim.v.count1))
      if view.starts[index] then api.nvim_win_set_cursor(win, { view.starts[index], 0 }) end
    end
  end

  vim.keymap.set("n", "j", move(1), { buffer = buf })
  vim.keymap.set("n", "k", move(-1), { buffer = buf })
  vim.keymap.set("n", "<leader>q", editor_window.focus, { buffer = buf, desc = "Return to editor" })
  vim.keymap.set("n", "q", function()
    editor_window.focus()
    api.nvim_win_close(win, true)
  end, { buffer = buf })
  vim.keymap.set("n", "<CR>", function() go_to_source(items[current()], source_win) end, { buffer = buf })

  api.nvim_create_autocmd("CursorMoved", { buffer = buf, callback = highlight_current })
  local refresh = api.nvim_create_autocmd({ "DiagnosticChanged", "WinResized" }, {
    callback = vim.schedule_wrap(render),
  })
  api.nvim_create_autocmd("BufWipeout", {
    buffer = buf,
    once = true,
    callback = function() api.nvim_del_autocmd(refresh) end,
  })
  render()
end

-- Focus this tab's panel, opening it if needed.
function M.focus()
  for _, win in ipairs(api.nvim_tabpage_list_wins(0)) do
    if vim.bo[api.nvim_win_get_buf(win)].filetype == FILETYPE then
      api.nvim_set_current_win(win)
      return
    end
  end
  open_panel()
end

return M
