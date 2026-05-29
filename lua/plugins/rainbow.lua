---@type NvPluginSpec
return {
  {
    "HiPhish/rainbow-delimiters.nvim",
    dependencies = "nvim-treesitter/nvim-treesitter",
    event = "BufReadPost",
    config = function()
      local rainbow_delimiters = require("rainbow-delimiters")

      -- Связываем группы плагина со стандартными цветами темы NvChad
      local function sync_with_theme()
        local hl_links = {
          RainbowDelimiterRed    = "DiagnosticError", -- Красный (из системных уведомлений)
          RainbowDelimiterYellow = "WarningMsg",      -- Желтый (из предупреждений)
          RainbowDelimiterBlue   = "Function",        -- Синий (цвет функций вашей темы)
          RainbowDelimiterOrange = "DiagnosticWarn",   -- Оранжевый
          RainbowDelimiterGreen  = "String",          -- Зеленый (цвет строк)
          RainbowDelimiterViolet = "Statement",       -- Фиолетовый (ключевые слова)
          RainbowDelimiterCyan   = "Special",         -- Бирюзовый (спец. символы)
        }

        for rainbow_group, theme_group in pairs(hl_links) do
          vim.api.nvim_set_hl(0, rainbow_group, { link = theme_group })
        end
      end

      -- Применяем цвета сразу
      sync_with_theme()

      -- Автокоманда: переназначать цвета, если вы меняете тему NvChad на лету через `<leader> th`
      vim.api.nvim_create_autocmd("ColorScheme", {
        callback = sync_with_theme,
      })

      -- Базовая конфигурация плагина
      vim.g.rainbow_delimiters = {
        strategy = {
          [""] = rainbow_delimiters.strategy["global"],
        },
        query = {
          [""] = "rainbow-delimiters",
          lua = "rainbow-blocks",
        },
        highlight = {
          "RainbowDelimiterRed",
          "RainbowDelimiterYellow",
          "RainbowDelimiterBlue",
          "RainbowDelimiterOrange",
          "RainbowDelimiterGreen",
          "RainbowDelimiterViolet",
          "RainbowDelimiterCyan",
        },
      }
    end,
  },
}

