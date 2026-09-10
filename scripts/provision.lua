local repo = assert(vim.env.DOTFILES_REPO, "DOTFILES_REPO is required")
local ok, err = xpcall(function()
  require("nvim-treesitter").install(require("config.parsers")):wait(300000)
  -- Install failures can be logged without throwing. Verify each parser/query.
  for _, lang in ipairs(require("config.parsers")) do
    assert(vim.treesitter.language.add(lang), "Parser missing: " .. lang)
    assert(vim.treesitter.query.get(lang, "highlights"), "Highlight query missing: " .. lang)
  end
  local lock = vim.json.decode(table.concat(vim.fn.readfile(repo .. "/nvim/lazy-lock.json"), "\n"))
  for name, entry in pairs(lock) do
    local plugin = assert(require("lazy.core.config").plugins[name], "Plugin missing: " .. name)
    local result = vim.system({ "git", "-C", plugin.dir, "rev-parse", "HEAD" }, { text = true }):wait()
    assert(result.code == 0 and vim.trim(result.stdout) == entry.commit, "Plugin revision mismatch: " .. name)
  end
end, debug.traceback)
if not ok then io.stderr:write(err .. "\n"); vim.cmd("cquit 1") end
print("All locked plugins and " .. #require("config.parsers") .. " parsers verified.")
vim.cmd("qa!")
