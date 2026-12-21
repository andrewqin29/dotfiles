-- The homepage picture: Braille dots on shaded cells, made with
-- screensaver/braille.py (97 columns, 25 rows).
local ART_FILE = vim.fn.stdpath("config") .. "/assets/starry_night-braille.ans"

-- Rounded to 16 levels per channel, which keeps the number of highlight groups
-- down without visibly changing the picture.
local function rounded_hex(...)
  local channels = vim.tbl_map(function(n)
    return bit.bor(bit.band(tonumber(n), 0xF0), 8)
  end, { ... })
  return string.format("%02x%02x%02x", unpack(channels))
end

local function dashboard_window()
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "alpha" then
      return win
    end
  end
end

return {
  "goolord/alpha-nvim",
  event = "VimEnter",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  config = function()
    local alpha = require("alpha")
    local dashboard = require("alpha.themes.dashboard")
    local colors = require("config.starry_night")

    vim.api.nvim_set_hl(0, "AlphaShortcut", { fg = colors.gold, bold = true })
    vim.api.nvim_set_hl(0, "AlphaButtons", { fg = colors.pale })
    vim.api.nvim_set_hl(0, "AlphaFooter", { fg = colors.moon })

    -- Alpha can't display ANSI colors, so the art becomes plain lines plus a
    -- highlight for each run of color. Built on first draw, because this file
    -- also runs when opening a file directly.
    local lines, highlights
    local header = {
      type = "group",
      val = function()
        if not lines then
          lines, highlights = {}, {}
          for _, ansi in ipairs(vim.fn.readfile(ART_FILE)) do
            local chars, spans, col = {}, {}, 0
            for r, g, b, bg_r, bg_g, bg_b, char in
              ansi:gmatch("38;2;(%d+);(%d+);(%d+);48;2;(%d+);(%d+);(%d+)m(.-)\27")
            do
              local fg, bg = rounded_hex(r, g, b), rounded_hex(bg_r, bg_g, bg_b)
              local group = "AlphaArt" .. fg .. "_" .. bg
              local last = spans[#spans]
              local stop = col + #char -- in bytes; a Braille character is 3
              if last and last[1] == group then
                last[3] = stop
              else
                vim.api.nvim_set_hl(0, group, { fg = "#" .. fg, bg = "#" .. bg })
                table.insert(spans, { group, col, stop })
              end
              table.insert(chars, char)
              col = stop
            end
            table.insert(lines, table.concat(chars))
            table.insert(highlights, spans)
          end
        end

        -- Hidden in panes too narrow to fit it.
        if vim.api.nvim_win_get_width(dashboard_window() or 0) < vim.fn.strdisplaywidth(lines[1]) then
          return {}
        end
        return { { type = "text", val = lines, opts = { hl = highlights, position = "center" } } }
      end,
    }

    local buttons = dashboard.section.buttons
    buttons.val = {
      dashboard.button("f", "Find file", ":Telescope find_files hidden=true no_ignore=true<CR>"),
      dashboard.button("e", "New file", ":ene <BAR> startinsert<CR>"),
      dashboard.button("c", "Configuration", ":e " .. vim.fn.stdpath("config") .. "/init.lua<CR>"),
      dashboard.button("u", "Update plugins", ":Lazy sync<CR>"),
      dashboard.button("r", "Recently opened files", ":Telescope oldfiles<CR>"),
      dashboard.button("q", "Quit", ":qa<CR>"),
    }
    for _, button in ipairs(buttons.val) do
      button.opts.position = "center"
      button.opts.hl = "AlphaButtons"
      button.opts.hl_shortcut = "AlphaShortcut"
    end

    -- Footer: a quote, then a live version · time line. Alpha aligns the lines
    -- as a block, so the quote is padded to center it.
    local version = vim.version()
    local prefix = ("nvim %d.%d.%d · "):format(version.major, version.minor, version.patch)
    local quote = "We can go up."
    local padding = (" "):rep(math.floor((vim.fn.strdisplaywidth(prefix .. "00:00:00") - #quote) / 2))
    local footer = dashboard.section.footer
    footer.val = { "", padding .. quote, "", prefix .. "00:00:00" }
    footer.opts.position = "center"
    footer.opts.hl = "AlphaFooter"

    local clock = vim.uv.new_timer()
    local update_clock = vim.schedule_wrap(function()
      local win = dashboard_window()
      if not win then return end
      local buf = vim.api.nvim_win_get_buf(win)
      for number, line in ipairs(vim.api.nvim_buf_get_lines(buf, 0, -1, false)) do
        local start = line:find(prefix, 1, true)
        if start then
          local modifiable = vim.bo[buf].modifiable
          vim.bo[buf].modifiable = true
          vim.api.nvim_buf_set_lines(buf, number - 1, number, false,
            { line:sub(1, start - 1) .. prefix .. os.date("%H:%M:%S") })
          vim.bo[buf].modifiable = modifiable
        end
      end
    end)
    vim.api.nvim_create_autocmd("User", {
      pattern = "AlphaReady",
      callback = function() clock:start(0, 1000, update_clock) end,
    })
    vim.api.nvim_create_autocmd("User", {
      pattern = "AlphaClosed",
      callback = function() clock:stop() end,
    })

    dashboard.opts.layout = {
      { type = "padding", val = 2 },
      {
        type = "group",
        val = { header, { type = "padding", val = 2 }, buttons, footer },
        opts = { position = "v_center" },
      },
    }
    alpha.setup(dashboard.opts)
  end,
}
