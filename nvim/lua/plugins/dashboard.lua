return {
  "goolord/alpha-nvim",
  event = "VimEnter",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  config = function()
    local alpha = require("alpha")
    local dashboard = require("alpha.themes.dashboard")

    local colors = require("config.starry_night")
    vim.api.nvim_set_hl(0, "AlphaShortcut", { fg = colors.gold, bold = true })
    vim.api.nvim_set_hl(0, "AlphaButtons",  { fg = colors.pale })
    vim.api.nvim_set_hl(0, "AlphaFooter",   { fg = colors.moon })

    -- Alpha can't display ANSI colors, so turn the art into plain lines plus a
    -- highlight for each run of color. Rounding the colors keeps the number of
    -- highlight groups down without visibly changing the picture.
    local function load_art(path)
      local art = { lines = {}, highlights = {}, width = 0 }
      for _, ansi in ipairs(vim.fn.readfile(path)) do
        local chars, spans, col = {}, {}, 0
        for r, g, b, char in ansi:gmatch("\27%[38;2;(%d+);(%d+);(%d+)m(.-)\27%[0m") do
          local hex = string.format("%02x%02x%02x", bit.bor(bit.band(r, 0xF0), 8),
            bit.bor(bit.band(g, 0xF0), 8), bit.bor(bit.band(b, 0xF0), 8))
          local group = "AlphaArt" .. hex
          local last = spans[#spans]
          if last and last[1] == group then
            last[3] = col + #char
          else
            vim.api.nvim_set_hl(0, group, { fg = "#" .. hex })
            spans[#spans + 1] = { group, col, col + #char }
          end
          chars[#chars + 1] = char
          col = col + #char
        end
        art.lines[#art.lines + 1] = table.concat(chars)
        art.highlights[#art.highlights + 1] = spans
        art.width = math.max(art.width, col)
      end
      return art
    end

    local function dashboard_width()
      for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        if vim.bo[vim.api.nvim_win_get_buf(win)].filetype == "alpha" then
          return vim.api.nvim_win_get_width(win)
        end
      end
      return vim.api.nvim_win_get_width(0)
    end

    -- Built on first draw, because this file also runs when opening a file
    -- directly. Hidden in panes too narrow to fit it.
    local art
    local header = {
      type = "group",
      val = function()
        art = art or load_art(vim.fn.stdpath("config") .. "/assets/starry_night.ans")
        if dashboard_width() < art.width then return {} end
        return { { type = "text", val = art.lines, opts = { hl = art.highlights, position = "center" } } }
      end,
    }

    dashboard.section.buttons.val = {
      dashboard.button("f", "Find file", ":Telescope find_files hidden=true no_ignore=true<CR>"),
      dashboard.button("e", "New file", ":ene <BAR> startinsert<CR>"),
      dashboard.button("c", "Configuration", ":e " .. vim.fn.stdpath("config") .. "/init.lua<CR>"),
      dashboard.button("u", "Update plugins", ":Lazy sync<CR>"),
      dashboard.button("r", "Recently opened files", ":Telescope oldfiles<CR>"),
      dashboard.button("q", "Quit", ":qa<CR>"),
    }
    for _, b in ipairs(dashboard.section.buttons.val) do
      b.opts.position = "center"
      b.opts.hl = "AlphaButtons"
      b.opts.hl_shortcut = "AlphaShortcut"
    end

    -- footer: centered quote, then a live version · time line
    local ver = vim.version()
    local ver_str = "nvim " .. tostring(ver.major) .. "." .. tostring(ver.minor) .. "." .. tostring(ver.patch)
    local q1 = "An idiot in motion goes further than"
    local q2 = "a genius at rest."
    local ver_line = ver_str .. " · 00:00:00"
    -- individual window-centering: pre-pad shorter lines (alpha block-aligns)
    local padq2 = string.rep(" ", math.floor((#q1 - #q2) / 2))
    local padver = string.rep(" ", math.floor((#q1 - #ver_line) / 2))
    dashboard.section.footer.val = {
      "",
      q1,
      padq2 .. q2,
      "",
      padver .. ver_line,
    }
    dashboard.section.footer.opts.position = "center"
    dashboard.section.footer.opts.hl = "AlphaFooter"

    -- live clock: rewrite the footer's version·time line every second,
    -- stopping once the dashboard buffer is gone
    local clock = vim.uv.new_timer()
    vim.api.nvim_create_autocmd("User", {
      pattern = "AlphaClosed",
      once = true,
      callback = function() clock:stop(); clock:close() end,
    })
    clock:start(1000, 1000, function()
      vim.schedule(function()
        for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
          local buf = vim.api.nvim_win_get_buf(win)
          if vim.bo[buf].filetype ~= "alpha" then goto continue end
          local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
          for ln = #lines, 1, -1 do
            local idx = lines[ln]:find(ver_str, 1, true) -- plain substring; line is padded
            if idx then
              local prefix = lines[ln]:sub(1, idx - 1)  -- keep centering padding
              local was_mod = vim.bo[buf].modifiable
              vim.bo[buf].modifiable = true
              vim.api.nvim_buf_set_lines(buf, ln - 1, ln, false,
                                         { prefix .. ver_str .. " · " .. os.date("%H:%M:%S") })
              vim.bo[buf].modifiable = was_mod
              break
            end
          end
          ::continue::
        end
      end)
    end)

    -- vertically center the whole dashboard block
    dashboard.opts.layout = {
      { type = "padding", val = 2 },
      {
        type = "group",
        val = {
          header,
          { type = "padding", val = 2 },
          dashboard.section.buttons,
          dashboard.section.footer,
        },
        opts = { position = "v_center" },
      },
    }

    alpha.setup(dashboard.opts)
  end,
}