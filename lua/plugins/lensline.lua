---@type NvPluginSpec
local specs = {
  "oribarilan/lensline.nvim",
  event = "LspAttach",
  config = function()
    require("lensline").setup {
      profiles = {
        {
          name = 'colorful',
          providers = {
            -- {
            --   name = "usages",
            --   enabled = true,
            --   include = { "refs" },
            --   breakdown = true,
            --   show_zero = true,
            --   icon_for_single = "󰌹 ",
            --   highlight = 'Function',
            -- },
            {
              name = "last_author",
              enabled = true,
              highlight = 'String',
            },
            {
              name = "diagnostics",
              enabled = true,
              min_level = "WARN",
            },
          },
          style = {
            separator = " / ",
            -- highlight = "Comment",
            prefix = "┃ ",
            placement = "above",
            use_nerdfont = true,
            render = "all",
          },
        },
      },
      limits = {
        exclude_gitignored = true,
        silence_lsp = true, -- suppress noisy LSP log messages (e.g., Pyright reference spam)
        debug_mode = false, -- enable debug output for development, see CONTRIBUTE.md
        max_lines = 5000,
        max_lenses = 70,
      },
      provider_timeout_ms = 30000,
      debounce_ms = 500,
      focused_debounce_ms = 200,
      silence_lsp = true,
      debug_mode = false, -- enable debug output for development, see CONTRIBUTE.md
    }
  end,
}
return specs

