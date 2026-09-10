local home = vim.env.HOME
local paths = { home .. "/.local/bin", home .. "/.cargo/bin", home .. "/.local/share/dotfiles/npm/node_modules/.bin" }
if vim.fn.has("macunix") == 1 then
  vim.list_extend(paths, { "/opt/homebrew/opt/llvm/bin", "/usr/local/opt/llvm/bin" })
end
for i = #paths, 1, -1 do
  if vim.fn.isdirectory(paths[i]) == 1 then vim.env.PATH = paths[i] .. ":" .. vim.env.PATH end
end
-- macOS retains Neovim's native pbcopy/pbpaste provider.
if vim.fn.has("wsl") == 1 then
  if vim.fn.executable("win32yank.exe") == 1 then
    vim.g.clipboard = {
      name = "win32yank-wsl",
      copy = { ["+"] = { "win32yank.exe", "-i", "--crlf" }, ["*"] = { "win32yank.exe", "-i", "--crlf" } },
      paste = { ["+"] = { "win32yank.exe", "-o", "--lf" }, ["*"] = { "win32yank.exe", "-o", "--lf" } },
      cache_enabled = 0,
    }
  elseif vim.env.WAYLAND_DISPLAY and vim.fn.executable("wl-copy") == 1 and vim.fn.executable("wl-paste") == 1 then
    vim.g.clipboard = "wl-copy"
  else
    vim.schedule(function()
      vim.notify("WSL clipboard helper missing. Install win32yank.exe, then run :checkhealth vim.provider", vim.log.levels.WARN)
    end)
  end
end
