-- Keep only your personal keybinding overrides here. Add new bindings with
-- o.bind or replace defaults with o.rebind.

-- See current bindings and descriptions:
--   omarchy menu keybindings --print

-- To disable every Omarchy default binding, set this in
-- ~/.config/hypr/hyprland.lua before require("default.hypr.omarchy"), then add
-- only the bindings you want below:
--   omarchy_default_bindings = false

-- To disable all preinstalled app/webapp bindings, set:
--   omarchy_preinstalled_bindings = false

-- Add a new binding.
-- o.bind("SUPER + SHIFT + R", "SSH", "alacritty -e ssh your-server")

-- Change an existing binding. o.rebind takes the same arguments as o.bind.
-- This example replaces the default file manager with Flea.
-- o.rebind("SUPER + SHIFT + F", "File manager", { launch = "flea" })

-- Some SUPER keys go to nvim when it has focus, so they can act inside
-- diffview: H/L move between its panes and -/= move the divider between the
-- two sides of the diff. nvim does the usual thing below whenever diffview
-- can't use the key (see ~/.config/nvim/lua/plugins/diffview.lua). nvim titles
-- its window "nvim ...". Key down/up are sent separately, as for SUPER + W below.
local function nvim_or(key, dispatcher, expression)
  local function run()
    local window = hl.get_active_window()
    if window and window.class == "com.mitchellh.ghostty" and (window.title or ""):match("^nvim") then
      hl.dispatch(hl.dsp.send_key_state({ mods = "SUPER", key = key, state = "down" }))
      hl.timer(function()
        hl.dispatch(hl.dsp.send_key_state({ mods = "SUPER", key = key, state = "up" }))
      end, { timeout = 50, type = "oneshot" })
    else
      hl.dispatch(dispatcher)
    end
  end

  o.bind_expressions[run] = expression
  return run
end

local function focus(direction)
  local expression = ('hl.dsp.focus({ direction = "%s" })'):format(direction)
  return hl.dsp.focus({ direction = direction }), expression
end

local function resize(x, y)
  y = y or 0
  local expression = ("hl.dsp.window.resize({ x = %d, y = %d, relative = true })"):format(x, y)
  return hl.dsp.window.resize({ x = x, y = y, relative = true }), expression
end

-- Bind a key that keeps acting while held: once on press, then every REPEAT_MS
-- after it has been held for HOLD_DELAY_MS, until it is released. Hyprland's
-- own repeating binds wait for the keyboard's repeat delay (250 ms), which
-- also sets how soon held keys repeat when typing.
local HOLD_DELAY_MS, REPEAT_MS = 500, 60

-- Each press and release starts a new hold, which stops the old one's timers.
-- All held keys share the counter, so letting go of any of them stops the lot.
local hold = 0

local function rebind_held(keys, description, action)

  local function step(this_hold)
    if this_hold ~= hold then return end
    action()
    hl.timer(function() step(this_hold) end, { timeout = REPEAT_MS, type = "oneshot" })
  end

  local function press()
    hold = hold + 1
    local this_hold = hold
    action()
    hl.timer(function() step(this_hold) end, { timeout = HOLD_DELAY_MS, type = "oneshot" })
  end

  local function release()
    hold = hold + 1
  end

  o.bind_expressions[press] = o.bind_expressions[action]
  o.rebind(keys, description, press)
  -- As in Omarchy's o.bind_hold: the release still counts when SUPER or
  -- another key is let go first, and the key still reaches apps.
  o.bind(keys, description .. " (stop)", release,
    { release = true, transparent = true, ignore_mods = true, non_consuming = true })
end

-- Finer width resizing with SUPER + - and SUPER + = (Omarchy default: 100px).
-- Hold either key to keep resizing. Keycodes 20 and 21 are the - and = keys.
rebind_held("SUPER + code:20", "Expand window left", nvim_or("minus", resize(-15)))
rebind_held("SUPER + code:21", "Shrink window left", nvim_or("equal", resize(15)))

-- The same for height with SHIFT (Omarchy default: 100px).
local function resize_height(y)
  local action, expression = resize(0, y)
  local function run() hl.dispatch(action) end
  o.bind_expressions[run] = expression
  return run
end

rebind_held("SUPER + SHIFT + code:20", "Shrink window up", resize_height(-15))
rebind_held("SUPER + SHIFT + code:21", "Expand window down", resize_height(15))

-- Vim-style window focus.
o.bind("SUPER + H", "Focus on left window", nvim_or("H", focus("l")))
o.rebind("SUPER + J", "Focus on below window", hl.dsp.focus({ direction = "d" })) -- was: toggle window split
o.rebind("SUPER + K", "Focus on above window", hl.dsp.focus({ direction = "u" })) -- was: keybindings menu
o.rebind("SUPER + L", "Focus on right window", nvim_or("L", focus("r"))) -- was: cycle workspace layout

-- Choose where the next window opens. Only dwindle has preselect; other layouts
-- show a "no such layoutmsg" error for it, so there the window opens as usual.
local function preselect(direction)
  local workspace = hl.get_active_workspace()
  if workspace and workspace.tiled_layout == "dwindle" then
    hl.dispatch(hl.dsp.layout("preselect " .. direction))
  end
end

-- Open a new terminal in a chosen direction from the focused window. It starts
-- in the focused terminal's directory.
local function terminal_split(direction)
  local launch = o.launch_terminal()
  local function split()
    preselect(direction)
    launch()
  end

  o.bind_commands[split] = "omarchy-launch-terminal"
  return split
end

-- Swap the focused window with its neighbour.
o.rebind("SUPER + LEFT", "Swap window to the left", hl.dsp.window.swap({ direction = "l" })) -- was: focus left
o.rebind("SUPER + RIGHT", "Swap window to the right", hl.dsp.window.swap({ direction = "r" })) -- was: focus right
o.rebind("SUPER + UP", "Swap window up", hl.dsp.window.swap({ direction = "u" })) -- was: focus above
o.rebind("SUPER + DOWN", "Swap window down", hl.dsp.window.swap({ direction = "d" })) -- was: focus below

-- Open a new Chrome window in a chosen direction from the focused window.
-- --profile-directory skips the "Who's using Chrome?" picker. Without it, with
-- two profiles, the picker stays open and every --new-window just refocuses it.
-- (~/.config/chrome-flags.conf now sets it for every launch too.)
local function chrome_split(direction)
  local command = o.launch("google-chrome-stable --profile-directory=Default --new-window")
  local function split()
    preselect(direction)
    hl.exec_cmd(command)
  end

  o.bind_commands[split] = command
  return split
end

-- MOD3 is Caps Lock held down, via caps:hyper in input.lua.
o.bind("SUPER + MOD3 + H", "New Chrome to the left", chrome_split("l"))
o.bind("SUPER + MOD3 + J", "New Chrome below", chrome_split("d"))
o.bind("SUPER + MOD3 + K", "New Chrome above", chrome_split("u"))
o.bind("SUPER + MOD3 + L", "New Chrome to the right", chrome_split("r"))

-- Vim-style keys for new terminals.
o.bind("SUPER + SHIFT + H", "New terminal to the left", terminal_split("l"))
o.bind("SUPER + SHIFT + J", "New terminal below", terminal_split("d"))
o.bind("SUPER + SHIFT + K", "New terminal above", terminal_split("u"))
o.bind("SUPER + SHIFT + L", "New terminal to the right", terminal_split("r"))

-- SUPER + W closes the current tab in Chrome and the window everywhere else.
-- Key down/up are sent separately, as in Omarchy's clipboard bindings, because
-- send_shortcut can leave synthetic keys stuck.
local function close_tab_or_window()
  local window = hl.get_active_window()
  if window and window.class == "google-chrome" then
    hl.dispatch(hl.dsp.send_key_state({ mods = "CTRL", key = "W", state = "down" }))
    hl.timer(function()
      hl.dispatch(hl.dsp.send_key_state({ mods = "CTRL", key = "W", state = "up" }))
    end, { timeout = 50, type = "oneshot" })
  else
    hl.dispatch(hl.dsp.window.close())
  end
end

o.bind_expressions[close_tab_or_window] = "hl.dsp.window.close()"
o.rebind("SUPER + W", "Close window (tab in Chrome)", close_tab_or_window) -- was: close window

-- SUPER + V pastes as Omarchy's universal paste does, except that in a terminal
-- an image is pasted with Ctrl+V, which apps such as Claude Code read the image
-- from (see ~/dotfiles/bin/terminal-paste). Terminals are the windows tagged
-- "terminal" by Omarchy (dynamic tags end in "*").
local terminal_paste = os.getenv("HOME") .. "/dotfiles/bin/terminal-paste"

local function universal_paste()
  local window = hl.get_active_window()
  for _, tag in ipairs(window and window.tags or {}) do
    if tag:gsub("%*$", "") == "terminal" then
      hl.exec_cmd(terminal_paste)
      return
    end
  end

  hl.dispatch(hl.dsp.send_key_state({ mods = "CTRL", key = "V", state = "down" }))
  hl.timer(function()
    hl.dispatch(hl.dsp.send_key_state({ mods = "CTRL", key = "V", state = "up" }))
  end, { timeout = 50, type = "oneshot" })
end

o.bind_commands[universal_paste] = terminal_paste
o.rebind("SUPER + V", "Universal paste", universal_paste)

-- Remove SUPER + SHIFT + 1-0 (was: move window to workspace and follow it).
-- Number keys 1-0 are keycodes 10-19. SUPER + SHIFT + ALT + 1-0 still move a
-- window without following it.
for keycode = 10, 19 do
  hl.unbind("SUPER + SHIFT + code:" .. keycode)
end

-- Drag to select a screen region, as on macOS. SUPER + SHIFT + 4 is keycode 13.
o.bind("SUPER + SHIFT + code:13", "Screenshot region", "omarchy-capture-screenshot region")

-- MX Master thumb wheel controls volume. It reports as horizontal scrolling, so
-- this takes the place of sideways scrolling with the mouse.
o.bind("mouse_left", "Volume up 4% (thumb wheel)", { audio = "+4" })
o.bind("mouse_right", "Volume down 4% (thumb wheel)", { audio = "-4" })

-- Keybindings menu (moved from SUPER + K).
o.bind("SUPER + Y", "Keybindings", "omarchy-menu-keybindings")

-- Disable a default binding without replacing it.
-- hl.unbind("SUPER + SHIFT + B")

-- Shortcuts for apps removed from this system.
hl.unbind("SUPER + SHIFT + O") -- Obsidian
hl.unbind("SUPER + SHIFT + E") -- HEY email
hl.unbind("SUPER + SHIFT + ALT + E") -- HEY new email
hl.unbind("SUPER + SHIFT + C") -- HEY calendar
hl.unbind("SUPER + SHIFT + P") -- Google Photos
hl.unbind("SUPER + SHIFT + ALT + G") -- WhatsApp
hl.unbind("SUPER + CTRL + RETURN") -- Herdr
hl.unbind("SUPER + CTRL + K") -- Herdr keybindings
hl.unbind("SUPER + SHIFT + ALT + M") -- Cliamp
hl.unbind("SUPER + SHIFT + W") -- Omawrite

-- Logitech MX Keys examples:
-- o.bind("SUPER + H", nil, "voxtype record toggle")
-- o.bind("SUPER + PERIOD", nil, { panel = "omarchy.emojis" })
