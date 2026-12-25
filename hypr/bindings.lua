-- Personal keybindings on top of Omarchy's. o.bind adds one and o.rebind
-- replaces one. List them all with: omarchy menu keybindings --print
--
-- o.bind_expressions and o.bind_commands tell that menu what a Lua function
-- bound to a key does.

-- Press and release go separately, as in Omarchy's clipboard bindings, because
-- a single send_shortcut can leave keys stuck.
local function send_key(mods, key)
  hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "down" }))
  hl.timer(function()
    hl.dispatch(hl.dsp.send_key_state({ mods = mods, key = key, state = "up" }))
  end, { timeout = 50, type = "oneshot" })
end

local function has_visible_window(workspace)
  for _, window in ipairs(workspace and workspace:get_windows() or {}) do
    if window.mapped and not window.hidden then return true end
  end
  return false
end

-- Move focus as Hyprland does, but never onto a screen with no windows.
-- Shared with Neovim's Diffview fallback via hyprctl eval.
function o.focus_visible(direction)
  local action = hl.dsp.focus({ direction = direction })
  local target = hl.get_monitor(direction)
  if not target or target.id == hl.get_active_monitor().id
    or has_visible_window(target.active_special_workspace or target.active_workspace) then
    return hl.dispatch(action)
  end

  -- Scope the fallback override to this dispatch so window moves still work.
  local previous = hl.get_config("binds.window_direction_monitor_fallback")
  hl.config({ binds = { window_direction_monitor_fallback = false } })
  local ok, err = pcall(hl.dispatch, action)
  hl.config({ binds = { window_direction_monitor_fallback = previous } })
  if not ok then error(err) end
end

local function focus(direction)
  local function run() o.focus_visible(direction) end
  o.bind_expressions[run] = ('o.focus_visible("%s")'):format(direction)
  return run
end

local function resize(x, y)
  local function run() hl.dispatch(hl.dsp.window.resize({ x = x, y = y, relative = true })) end
  o.bind_expressions[run] = ("hl.dsp.window.resize({ x = %d, y = %d, relative = true })"):format(x, y)
  return run
end

-- Send a SUPER key to nvim when it has focus, so it can handle the key locally.
-- nvim does the usual action itself when diffview can't use the key (see
-- nvim/lua/plugins/diffview.lua). Over SSH it can't, so it only gets the key if
-- even_over_ssh is set.
local function nvim_or(key, action, even_over_ssh)
  local function run()
    local window = hl.get_active_window()
    local title = window and window.class == "com.mitchellh.ghostty" and window.title or ""
    if title:match("^nvim") and (even_over_ssh or not title:match("^nvim %(ssh%)")) then
      send_key("SUPER", key)
    else
      action()
    end
  end

  o.bind_expressions[run] = o.bind_expressions[action]
  return run
end

-- Bind a key that keeps acting while held. Hyprland's own repeating binds wait
-- only the keyboard's repeat delay (250 ms), which also sets how soon held keys
-- repeat when typing.
local HOLD_DELAY_MS, REPEAT_MS = 500, 60

-- Each press and release starts a new hold, which stops the old one's timers.
local hold = 0

local function rebind_held(keys, description, action)
  local function step(this_hold, delay)
    if this_hold ~= hold then return end
    action()
    hl.timer(function() step(this_hold, REPEAT_MS) end, { timeout = delay, type = "oneshot" })
  end

  local function press()
    hold = hold + 1
    step(hold, HOLD_DELAY_MS)
  end

  o.bind_expressions[press] = o.bind_expressions[action]
  o.rebind(keys, description, press)
  -- As in Omarchy's o.bind_hold: the release still counts when SUPER or
  -- another key is let go first, and the key still reaches apps.
  o.bind(keys, description .. " (stop)", function() hold = hold + 1 end,
    { release = true, transparent = true, ignore_mods = true, non_consuming = true })
end

-- Resize in smaller steps than Omarchy's 100px. Codes 20 and 21 are - and =.
rebind_held("SUPER + code:20", "Expand window left", nvim_or("minus", resize(-15, 0)))
rebind_held("SUPER + code:21", "Shrink window left", nvim_or("equal", resize(15, 0)))
rebind_held("SUPER + SHIFT + code:20", "Expand window down", resize(0, 15))
rebind_held("SUPER + SHIFT + code:21", "Shrink window up", resize(0, -15))

o.bind("SUPER + H", "Focus on left window", nvim_or("H", focus("l")))
o.rebind("SUPER + J", "Focus on below window", focus("d")) -- was: toggle window split
o.rebind("SUPER + K", "Focus on above window", focus("u")) -- was: keybindings menu
o.rebind("SUPER + L", "Focus on right window", nvim_or("L", focus("r"))) -- was: cycle workspace layout

o.rebind("SUPER + LEFT", "Swap window to the left", hl.dsp.window.swap({ direction = "l" })) -- was: focus left
o.rebind("SUPER + RIGHT", "Swap window to the right", hl.dsp.window.swap({ direction = "r" })) -- was: focus right
o.rebind("SUPER + UP", "Swap window up", hl.dsp.window.swap({ direction = "u" })) -- was: focus above
o.rebind("SUPER + DOWN", "Swap window down", hl.dsp.window.swap({ direction = "d" })) -- was: focus below

-- Open a window in a chosen direction from the focused one. Only the dwindle
-- layout has preselect; the others show an error for it.
local function split(direction, launch)
  local function run()
    local workspace = hl.get_active_workspace()
    if workspace and workspace.tiled_layout == "dwindle" then
      hl.dispatch(hl.dsp.layout("preselect " .. direction))
    end
    launch()
  end

  o.bind_commands[run] = o.bind_commands[launch]
  return run
end

local launch_terminal = o.launch_terminal()

-- --profile-directory skips the "Who's using Chrome?" picker, which otherwise
-- stays open and takes the focus of every new window.
local chrome = o.launch("google-chrome-stable --profile-directory=Default --new-window")
local function launch_chrome() hl.exec_cmd(chrome) end
o.bind_commands[launch_chrome] = chrome

for _, side in ipairs({
  { key = "H", direction = "l", name = "to the left" },
  { key = "J", direction = "d", name = "below" },
  { key = "K", direction = "u", name = "above" },
  { key = "L", direction = "r", name = "to the right" },
}) do
  o.bind("SUPER + SHIFT + " .. side.key, "New terminal " .. side.name, split(side.direction, launch_terminal))
  -- MOD3 is Caps Lock held down (see input.lua).
  o.bind("SUPER + MOD3 + " .. side.key, "New Chrome " .. side.name, split(side.direction, launch_chrome))
end

-- Incognito to the right of a focused Chrome window, the editor elsewhere.
local editor = "omarchy-launch-editor"
local open_incognito = split("r", function() hl.exec_cmd(chrome .. " --incognito") end)

local function incognito_or_editor()
  local window = hl.get_active_window()
  if window and window.class == "google-chrome" then
    open_incognito()
  else
    hl.exec_cmd(editor)
  end
end

o.bind_commands[incognito_or_editor] = editor
o.rebind("SUPER + SHIFT + N", "Editor, or Chrome incognito to the right", incognito_or_editor) -- was: editor

local function close_tab_or_window()
  local window = hl.get_active_window()
  if window and window.class == "google-chrome" then
    send_key("CTRL", "W")
  else
    hl.dispatch(hl.dsp.window.close())
  end
end

o.bind_expressions[close_tab_or_window] = "hl.dsp.window.close()"
o.rebind("SUPER + W", "Close window, Chrome tab or Neovim buffer", nvim_or("W", close_tab_or_window, true)) -- was: close window

-- Chrome's CTRL + SHIFT + T, which reopens the last closed tab or window.
local activity = "omarchy-launch-tui btop"

local function reopen_tab_or_activity()
  local window = hl.get_active_window()
  if window and window.class == "google-chrome" then
    send_key("CTRL SHIFT", "T")
  else
    hl.exec_cmd(activity)
  end
end

o.bind_commands[reopen_tab_or_activity] = activity
o.rebind("SUPER + SHIFT + T", "Activity, or reopen closed Chrome tab", reopen_tab_or_activity) -- was: activity

-- As Omarchy's universal paste, except that terminals can paste images too
-- (see bin/terminal-paste). Dynamic window tags end in "*".
local terminal_paste = os.getenv("HOME") .. "/dotfiles/bin/terminal-paste"

local function universal_paste()
  local window = hl.get_active_window()
  for _, tag in ipairs(window and window.tags or {}) do
    if tag:gsub("%*$", "") == "terminal" then
      hl.exec_cmd(terminal_paste)
      return
    end
  end
  send_key("CTRL", "V")
end

o.bind_commands[universal_paste] = terminal_paste
o.rebind("SUPER + V", "Universal paste", universal_paste)

-- Codes 10 to 19 are 1 to 0 (was: move window to workspace and follow it).
for keycode = 10, 19 do
  hl.unbind("SUPER + SHIFT + code:" .. keycode)
end

-- SUPER + SHIFT + 4, as on macOS.
o.bind("SUPER + SHIFT + code:13", "Screenshot region", "omarchy-capture-screenshot region")

-- The MX Master's thumb wheel reports as horizontal scrolling.
o.bind("mouse_left", "Volume up 4% (thumb wheel)", { audio = "+4" })
o.bind("mouse_right", "Volume down 4% (thumb wheel)", { audio = "-4" })

o.bind("SUPER + Y", "Keybindings", "omarchy-menu-keybindings") -- moved from SUPER + K

hl.unbind("SUPER + T") -- toggle window floating/tiling

-- Shortcuts for apps I don't use.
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
