---@type NPluginSpec
local specs = {
  "oribarilan/lensline.nvim",
  event = "LspAttach",
  config = function()
    require("lensline").setup {
      profiles = {
        {
          name = "colorful",
          providers = {
            -- {
            --   name = "usages",
            --   enabled = true,
            --   include = { "refs" },
            --   breakdown = false,
            --   show_zero = false,
            --   icon_for_single = "󰌹 ",
            --   highlight = "Function",
            -- },
            {
              name = "last_author",
              enabled = true,
              highlight = "String",
            },
            {
              name = "diagnostics",
              enabled = true,
              min_level = "WARN",
            },
          },
          style = {
            separator = " / ",
            prefix = "┃ ",
            placement = "above",
            use_nerdfont = true,
            render = "all",
          },
        },
        {
          name = "focused",
          providers = {
            {
              name = "usages",
              enabled = true,
              include = { "refs" },
              breakdown = false,
              show_zero = false,
              icon_for_single = "󰌹 ",
              highlight = "Function",
            },
            {
              name = "last_author",
              enabled = true,
              highlight = "String",
            },
          },
          style = {
            separator = " / ",
            prefix = "",
            placement = "inline",
            use_nerdfont = true,
            render = "focused",
          },
        },
      },
      limits = {
        exclude_gitignored = true,
        max_lines = 1000,
        max_lenses = 40,
      },
      provider_timeout_ms = 30000,
      debounce_ms = 800,
      focused_debounce_ms = 200,
      silence_lsp = true,
      debug_mode = false,
    }
  end,
  keys = {
    { "<leader>lv", "<cmd>LenslineToggleView<cr>", desc = "Toggle lensline" },
    {
      "<leader>lp",
      function()
        local current = require("lensline").get_active_profile()
        local next = current == "colorful" and "focused" or "colorful"
        require("lensline").switch_profile(next)
        vim.notify("lensline: " .. next, vim.log.levels.INFO)
      end,
      desc = "Switch lensline profile",
    },
  },
}
return specs

