---@type NvPluginSpec
local spec = {
  "hrsh7th/nvim-cmp",
  cmd = nil,
  ft = nil,

  opts = {
    sources = {
      { name = "nvim_lsp", priority = 1000 },
      { name = "luasnip", priority = 750 },
      { name = "buffer", priority = 500 },
      { name = "async_path", priority = 400 },
      { name = "nvim_lua", priority = 300 },
    },
    performance = {
        fetching_timeout = 10000,
    },
  },

  config = function(_, opts)
    local cmp = require "cmp"
    cmp.setup(opts)
  end,
}

return spec
