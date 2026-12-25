-- Git diffs and history in side-by-side views.
--   :DiffviewOpen                 unstaged and staged changes (- stages or unstages a file;
--                                 for a single hunk, gitsigns' <leader>hs)
--   :DiffviewOpen abc123..def456  diff between two commits (also HEAD~3, main...feature)
--   :DiffviewFileHistory [path]   commit history, of the repo or of one file
-- Diffs show the whole file, with no folds hiding unchanged lines; ]c and [c
-- (vim's built-in diff motions) jump to the next and previous hunk.
-- <leader>gt toggles the diff off (no highlighting, panes scroll on their own)
-- and back on.

-- Hyprland passes SUPER + H/L/-/= on when the focused window's title starts with
-- "nvim" (see hypr/bindings.lua), so nvim sets its own title. In diffview, H/L
-- move between its panes and -/= move the divider between the two sides of the
-- diff. Anywhere else, or at the edge of diffview, the key goes back to Hyprland
-- and does what it does outside nvim.
--
-- Over SSH, this nvim can't reach the Hyprland it's displayed on. Its title says
-- so, and Hyprland keeps these keys (CTRL + W, then H/L, moves between panes).
local over_ssh = vim.env.SSH_CONNECTION ~= nil

local function hyprctl(...)
  if not over_ssh then vim.system({ "hyprctl", ... }) end
end

local function in_diffview()
  local lib = package.loaded["diffview.lib"]
  return lib ~= nil and lib.get_current_view() ~= nil
end

local function super_move(direction, hypr_direction)
  return function()
    if in_diffview() and vim.fn.winnr(direction) ~= vim.fn.winnr() then
      vim.cmd.wincmd(direction)
    else
      hyprctl("eval", ('o.focus_visible("%s")'):format(hypr_direction))
    end
  end
end

local function super_divider(columns, hypr_pixels)
  return function()
    local windows = in_diffview() and vim.tbl_filter(function(win)
      return vim.wo[win].diff
    end, vim.api.nvim_tabpage_list_wins(0)) or {}
    if #windows >= 2 then
      -- The left side of the diff is the diff window nearest the left edge.
      table.sort(windows, function(a, b)
        return vim.api.nvim_win_get_position(a)[2] < vim.api.nvim_win_get_position(b)[2]
      end)
      vim.api.nvim_win_set_width(windows[1], vim.api.nvim_win_get_width(windows[1]) + columns)
    else
      local resize = ("hl.dsp.window.resize({ x = %d, y = 0, relative = true })"):format(hypr_pixels)
      hyprctl("dispatch", resize)
    end
  end
end

-- The diff's main window (the right side), and the layout it's in.
local function main_window()
  local view = require("diffview.lib").get_current_view()
  local layout = view and view.cur_layout
  local main = layout and layout:get_main_win()
  if main and main:is_valid() then
    return main.id, layout
  end
end

-- ]c / [c from the file panel: jump to the next or previous hunk in the open
-- diff without moving focus off the panel. The motion runs in the main window;
-- cursorbind and scrollbind carry the other side along.
--
-- nvim syncs scrollbind first and cursorbind second, which can leave the other
-- side's cursor inside its scrolloff margin. With focus in the panel, that
-- window later scrolls on its own (e.g. on a statusline redraw) and the sides
-- stay misaligned. Scrolling the main window down and back up re-runs the
-- scrollbind sync, which fixes it. The main window's scrolloff is 0 meanwhile
-- so its cursor stays on the hunk; a moved cursor would trigger cursorbind again.
local function panel_hunk_jump(motion)
  return function()
    local main = main_window()
    if not main then
      return
    end
    vim.api.nvim_win_call(main, function()
      if not pcall(vim.cmd.normal, { motion, bang = true }) then
        return
      end
      -- The local value is -1 when the window follows the global scrolloff.
      local scrolloff = vim.api.nvim_get_option_value("scrolloff", { scope = "local" })
      vim.wo.scrolloff = 0
      pcall(vim.cmd.normal, { vim.keycode("<C-e>"), bang = true })
      pcall(vim.cmd.normal, { vim.keycode("<C-y>"), bang = true })
      vim.api.nvim_set_option_value("scrolloff", scrolloff, { scope = "local" })
    end)
  end
end

local function focus_right_diff()
  local main = main_window()
  if main then
    vim.api.nvim_set_current_win(main)
  end
end

-- Count screen rows before a buffer line, including diff filler.
local function row_before(win, line)
  return vim.api.nvim_win_text_height(win, {
    end_row = line - 1,
    end_vcol = 0,
  }).all
end

-- A screen row on filler belongs to the next buffer line.
local function line_at_row(win, row)
  local position = vim.api.nvim_win_text_height(win, { max_height = row + 1 })
  return position.end_row + 1
end

local function toggle_diff()
  local main, layout = main_window()
  if not main then
    return
  end

  local current = vim.api.nvim_get_current_win()
  local on = not vim.wo[main].diff
  local panes = {}
  local focused, fallback
  for _, window in ipairs(layout.windows) do
    if window:is_valid() then
      local win = window.id
      local saved = vim.api.nvim_win_call(win, vim.fn.winsaveview)
      local pane = {
        win = win,
        saved = saved,
        cursor_row = row_before(win, saved.lnum)
          - row_before(win, saved.topline) + saved.topfill,
        has_file = not window:is_nulled(),
      }
      table.insert(panes, pane)
      if pane.has_file then
        if win == current then
          focused = pane
        end
        if not fallback or win == main then
          fallback = pane
        end
      end
    end
  end

  -- The file panel uses the right pane, or the side with a file for an
  -- addition or deletion.
  local anchor = focused or fallback
  if not anchor then
    return
  end

  for _, pane in ipairs(panes) do
    local options = vim.wo[pane.win]
    options.scrollbind = false
    options.cursorbind = false
    options.diff = on
  end

  -- Keep the anchor's cursor on the same screen row as filler reappears.
  -- With the diff on, all panes share the anchor's top screen row.
  local anchor_row = row_before(anchor.win, anchor.saved.lnum)
  local anchor_top = math.max(0, anchor_row - anchor.cursor_row)
  for _, pane in ipairs(panes) do
    local win, saved = pane.win, pane.saved
    if pane.has_file then
      local top = anchor_top
      if not on then
        top = math.max(0, row_before(win, saved.lnum) - pane.cursor_row)
      elseif pane ~= anchor then
        saved.lnum = line_at_row(win, anchor_row)
        saved.col = anchor.saved.col
        saved.coladd = 0
        saved.curswant = anchor.saved.curswant
      end
      saved.topline = line_at_row(win, top)
      saved.topfill = math.max(0, row_before(win, saved.topline) - top)
      vim.api.nvim_win_call(win, function()
        vim.fn.winrestview(saved)
      end)
    end
    -- A missing side has no cursor position to bind to.
    vim.wo[win].scrollbind = on and pane.has_file
    vim.wo[win].cursorbind = on and pane.has_file
  end
end

return {
  "sindrets/diffview.nvim",
  cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory", "DiffviewToggleFiles" },
  keys = {
    { "<leader>gd", "<cmd>DiffviewOpen<CR>", desc = "Git: changes (diffview)" },
    { "<leader>gh", "<cmd>DiffviewFileHistory %<CR>", desc = "Git: file history" },
    { "<leader>gH", "<cmd>DiffviewFileHistory<CR>", desc = "Git: repo history" },
    { "<leader>gq", "<cmd>DiffviewClose<CR>", desc = "Git: close diffview" },
  },
  init = function()
    vim.opt.title = true
    vim.opt.titlestring = over_ssh and "nvim (ssh) %t" or "nvim %t"
    -- Changed lines get only the line background, with no highlight of the
    -- changed characters within them.
    vim.opt.diffopt = vim.tbl_filter(function(item)
      return not vim.startswith(item, "inline:")
    end, vim.split(vim.o.diffopt, ","))
    vim.opt.diffopt:append("inline:none")
    local resize_modes = { "n", "i", "v" }
    local focus_modes = { "n", "i", "v", "t" }
    vim.keymap.set(focus_modes, "<D-h>", super_move("h", "l"), { desc = "Pane left (diffview) or window left" })
    vim.keymap.set(focus_modes, "<D-l>", super_move("l", "r"), { desc = "Pane right (diffview) or window right" })
    vim.keymap.set(resize_modes, "<D-->", super_divider(-2, -15), { desc = "Diff divider left or narrower window" })
    vim.keymap.set(resize_modes, "<D-=>", super_divider(2, 15), { desc = "Diff divider right or wider window" })
  end,
  opts = function()
    local actions = require("diffview.actions")
    -- <leader>e and <leader>o act on diffview's file panel instead of neo-tree.
    local toggle_panel = { "n", "<leader>e", actions.toggle_files, { desc = "Toggle diffview file panel" } }
    local toggle = { "n", "<leader>gt", toggle_diff, { desc = "Toggle the diff off or on" } }
    local panel_keys = {
      { "n", "]c", panel_hunk_jump("]c"), { desc = "Jump to the next hunk, keeping focus on the panel" } },
      { "n", "[c", panel_hunk_jump("[c"), { desc = "Jump to the previous hunk, keeping focus on the panel" } },
      { "n", "<leader>o", focus_right_diff, { desc = "Jump to the diff" } },
      toggle_panel,
      toggle,
    }
    return {
      keymaps = {
        view = {
          { "n", "<leader>o", actions.focus_files, { desc = "Jump to diffview file panel" } },
          toggle_panel,
          toggle,
        },
        file_panel = panel_keys,
        file_history_panel = panel_keys,
      },
      hooks = {
        diff_buf_win_enter = function(_, winid)
          -- Show the whole file; diffview folds unchanged lines.
          vim.wo[winid].foldenable = false
          -- Wrapping adds a different number of screen rows to each pane.
          vim.wo[winid].wrap = false
        end,
      },
    }
  end,
  config = function(_, opts)
    require("diffview").setup(opts)
    -- No background on changed lines: clear the group diffview maps
    -- DiffChange to. Diffview re-links it on every colorscheme change, so
    -- clear it again after that (this autocmd is registered after diffview's).
    local function clear_change_hl()
      vim.api.nvim_set_hl(0, "DiffviewDiffChange", {})
    end
    clear_change_hl()
    vim.api.nvim_create_autocmd("ColorScheme", { callback = clear_change_hl })
  end,
}
