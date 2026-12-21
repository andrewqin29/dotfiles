hl.config({
  input = {
    natural_scroll = true, -- mice only
    touchpad = { natural_scroll = true, scroll_factor = 0.15 }, -- Omarchy scrolls at 0.4

    -- Caps Lock is a held modifier (MOD3 in binds). This replaces Omarchy's
    -- shift_caps_compose, so the compose key is gone too.
    kb_options = "caps:hyper",
  },

  binds = {
    -- Faster thumb wheel volume and SUPER + scroll (default: 300 ms).
    scroll_event_delay = 150,
  },
})

-- Two-finger scrolling in terminals, which ignore scroll_factor above. Half of
-- Omarchy's speeds, set the way its own input.lua does.
local function terminal_scroll(class, title, factor)
  o.window(class, { scroll_touchpad = factor })
  o.window({ class = "(org\\.omarchy\\..*|TUI\\..*)", initial_title = title }, { scroll_touchpad = factor })
end

terminal_scroll("foot", "foot", 0.75)
terminal_scroll("com.mitchellh.ghostty", "Ghostty", 0.1)
