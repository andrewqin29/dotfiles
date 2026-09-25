return {
  "goolord/alpha-nvim",
  event = "VimEnter",
  dependencies = { "nvim-tree/nvim-web-devicons" },
  config = function()
    local alpha = require("alpha")
    local dashboard = require("alpha.themes.dashboard")

    -- pastel accents: header art pinkish-red, button keys pink
    vim.api.nvim_set_hl(0, "AlphaHeader",   { fg = "#f2aeb1" })
    vim.api.nvim_set_hl(0, "AlphaShortcut", { fg = "#f4c2c2", bold = true })
    vim.api.nvim_set_hl(0, "AlphaFooter",   { fg = "#b2b2ba" })

    -- header from assets/header.txt (replace with your own art)
    dashboard.section.header.val = vim.fn.readfile(vim.fn.stdpath("config") .. "/assets/header.txt")
    dashboard.section.header.opts.hl = "AlphaHeader"
    dashboard.section.header.opts.position = "center"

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
      b.opts.hl_shortcut = "AlphaShortcut"
    end

    -- footer: centered quote, then a live version · time line (light grey)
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
          dashboard.section.header,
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