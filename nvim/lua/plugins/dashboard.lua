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

    -- The homepage picture. starry_night-braille.ans is Braille dots on shaded
    -- cells, made with ~/dotfiles/screensaver/braille.py (97 columns, 25 rows);
    -- starry_night-ascii.ans is the earlier ASCII version. Change this to switch.
    local ART_FILE = "starry_night-braille.ans"

    -- Rounded to 16 levels per channel, which keeps the number of highlight
    -- groups down without visibly changing the picture.
    local function rounded_hex(r, g, b)
      return string.format("%02x%02x%02x", bit.bor(bit.band(r, 0xF0), 8),
        bit.bor(bit.band(g, 0xF0), 8), bit.bor(bit.band(b, 0xF0), 8))
    end

    -- Alpha can't display ANSI colors, so turn the art into plain lines plus a
    -- highlight for each run of color. Each cell has a text color (38;2) and,
    -- in the Braille art, a background color (48;2) too.
    local function load_art(path)
      local art = { lines = {}, highlights = {}, width = 0 }
      for _, ansi in ipairs(vim.fn.readfile(path)) do
        local chars, spans, col, cells = {}, {}, 0, 0
        for codes, char in ansi:gmatch("\27%[([%d;]+)m(.-)\27%[0m") do
          local fg, bg
          local n = vim.tbl_map(tonumber, vim.split(codes, ";"))
          local i = 1
          while i <= #n do
            if (n[i] == 38 or n[i] == 48) and n[i + 1] == 2 then
              local hex = rounded_hex(n[i + 2], n[i + 3], n[i + 4])
              if n[i] == 38 then fg = hex else bg = hex end
              i = i + 5
            else
              i = i + 1
            end
          end

          local group = "AlphaArt" .. (fg or "none") .. (bg and ("_" .. bg) or "")
          local last = spans[#spans]
          if last and last[1] == group then
            last[3] = col + #char
          else
            vim.api.nvim_set_hl(0, group, { fg = fg and "#" .. fg, bg = bg and "#" .. bg })
            spans[#spans + 1] = { group, col, col + #char }
          end
          chars[#chars + 1] = char
          col = col + #char -- highlights are in bytes; a Braille character is 3
          cells = cells + 1
        end
        art.lines[#art.lines + 1] = table.concat(chars)
        art.highlights[#art.highlights + 1] = spans
        art.width = math.max(art.width, cells)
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
        art = art or load_art(vim.fn.stdpath("config") .. "/assets/" .. ART_FILE)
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
    local quote = "We can go up."
    local ver_line = ver_str .. " · 00:00:00"
    -- individual window-centering: pre-pad the shorter line (alpha block-aligns)
    local w = vim.fn.strdisplaywidth
    local widest = math.max(w(quote), w(ver_line))
    local function centered(line)
      return string.rep(" ", math.floor((widest - w(line)) / 2)) .. line
    end
    dashboard.section.footer.val = {
      "",
      centered(quote),
      "",
      centered(ver_line),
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