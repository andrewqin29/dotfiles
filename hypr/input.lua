hl.config({
  input = {
    natural_scroll = true,

    -- Caps Lock is a held modifier (MOD3 in binds). This replaces Omarchy's
    -- shift_caps_compose, so the compose key is gone too.
    kb_options = "caps:hyper",
  },

  binds = {
    -- Faster thumb wheel volume and SUPER + scroll (default: 300 ms).
    scroll_event_delay = 150,
  },
})
