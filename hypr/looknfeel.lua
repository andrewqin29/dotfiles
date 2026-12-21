hl.config({
  general = {
    no_focus_fallback = true, -- Stop at the edge instead of cycling to another tile.
    gaps_in = 2, -- on each window's side, so the space between windows is double
    gaps_out = 4,
    col = { active_border = "rgb(ffffff)" },
  },

  decoration = { rounding = 0 },

  misc = {
    -- The Dell drops HDMI for a moment on resume, which restarts the lock
    -- screen. Show black meanwhile instead of "lockscreen died". The session
    -- stays locked either way.
    lockdead_screen_delay = 5000, -- the most Hyprland allows
  },
})

-- Terminal opacity: focused, then unfocused.
o.transparent_window({ tag = "terminal" }, "1 0.98")

-- Keep focus in Neovim when saving a .tex file scrolls Zathura, which makes
-- Zathura ask to be focused.
o.window("org.pwmt.zathura", { focus_on_activate = false })
