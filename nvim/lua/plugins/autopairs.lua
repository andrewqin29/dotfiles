return {
  "windwp/nvim-autopairs",
  event = "InsertEnter",
  opts = {},
  config = function(_, opts)
    local npairs = require("nvim-autopairs")
    npairs.setup(opts)
    -- In TeX, \[ opens display math; don't append a ] after it.
    local cond = require("nvim-autopairs.conds")
    for _, rule in ipairs(npairs.get_rules("[")) do
      -- Position 1 so it is checked before conditions that can allow the pair.
      rule:with_pair(cond.not_before_text("\\"), 1)
    end
  end,
}
