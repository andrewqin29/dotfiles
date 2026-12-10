-- Omarchy's display panel edits hl.monitor lines, so keep each on one line.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
hl.monitor({ output = "desc:Dell Inc. DELL S2725DS", mode = "2560x1440@99.95", position = "auto", scale = 1.6 })

-- Scale of X11 apps, which Hyprland leaves unscaled so they stay crisp.
local omarchy_gdk_scale = 2
hl.env("GDK_SCALE", tostring(omarchy_gdk_scale))
