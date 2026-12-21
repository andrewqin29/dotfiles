-- n/N repeat whichever came last: a search (/, ?, *, #) or a character jump
-- (f, F, t, T).
local char_search = false
local modes = { "n", "x", "o" }

-- Keep each key's usual meaning, but remember which kind of search it was.
local function track(keys, is_char_search)
  for _, key in ipairs(keys) do
    vim.keymap.set(modes, key, function()
      char_search = is_char_search
      return key
    end, { expr = true })
  end
end
track({ "f", "F", "t", "T", ";", "," }, true)
track({ "*", "#", "g*", "g#" }, false)

vim.api.nvim_create_autocmd("CmdlineEnter", {
  callback = function(event)
    if event.match == "/" or event.match == "?" then char_search = false end
  end,
})

for key, repeat_key in pairs({ n = ";", N = "," }) do
  vim.keymap.set(modes, key, function()
    return char_search and repeat_key or key
  end, { expr = true })
end
