-- Git diffs and history in side-by-side views.
--   :DiffviewOpen                 unstaged and staged changes (- stages or unstages a file;
--                                 for a single hunk, gitsigns' <leader>hs)
--   :DiffviewOpen abc123..def456  diff between two commits (also HEAD~3, main...feature)
--   :DiffviewFileHistory [path]   commit history, of the repo or of one file

-- Hyprland owns SUPER + H/L/-/= and passes them on only when the focused
-- window's title starts with "nvim" (see ~/.config/hypr/bindings.lua), so nvim
-- sets its own title. In diffview, H/L move between its panes and -/= move the
-- divider between the two sides of the diff. Anywhere else, or at the edge of
-- diffview, the key goes back to Hyprland and does what it does outside nvim.
local DIVIDER_STEP = 2 -- columns

local function in_diffview()
  local lib = package.loaded["diffview.lib"]
  return lib ~= nil and lib.get_current_view() ~= nil
end

local function hyprland(expression)
  vim.system({ "hyprctl", "dispatch", expression })
end

local function super_move(direction, hypr_direction)
  return function()
    if in_diffview() and vim.fn.winnr(direction) ~= vim.fn.winnr() then
      vim.cmd.wincmd(direction)
    else
      hyprland(('hl.dsp.focus({ direction = "%s" })'):format(hypr_direction))
    end
  end
end

-- The left side of the diff is the diff window nearest the left edge.
local function left_diff_window()
  local windows = vim.tbl_filter(function(win)
    return vim.wo[win].diff
  end, vim.api.nvim_tabpage_list_wins(0))
  table.sort(windows, function(a, b)
    return vim.api.nvim_win_get_position(a)[2] < vim.api.nvim_win_get_position(b)[2]
  end)
  return #windows >= 2 and windows[1] or nil
end

local function super_divider(columns, hypr_pixels)
  return function()
    local window = in_diffview() and left_diff_window()
    if window then
      vim.api.nvim_win_set_width(window, vim.api.nvim_win_get_width(window) + columns)
    else
      hyprland(("hl.dsp.window.resize({ x = %d, y = 0, relative = true })"):format(hypr_pixels))
    end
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
    vim.opt.titlestring = "nvim %t"
    local modes = { "n", "i", "v" }
    vim.keymap.set(modes, "<D-h>", super_move("h", "l"), { desc = "Pane left (diffview) or window left" })
    vim.keymap.set(modes, "<D-l>", super_move("l", "r"), { desc = "Pane right (diffview) or window right" })
    vim.keymap.set(modes, "<D-->", super_divider(-DIVIDER_STEP, -15), { desc = "Diff divider left or narrower window" })
    vim.keymap.set(modes, "<D-=>", super_divider(DIVIDER_STEP, 15), { desc = "Diff divider right or wider window" })
  end,
  opts = {},
}
