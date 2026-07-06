---@type NvPluginSpec
local spec = {
  -- Название плагина
  "stevearc/conform.nvim",

  -- Загружается при событии сохранения файла
  event = "BufWritePre",

  -- Опции для настройки
  opts = {
    formatters_by_ft = {
      lua = { "stylua" },
      python = { "ruff_format", "ruff_fix" },
      sql = { "pgformatter" },
    },

    formatters = {
      ruff_format = {
        args = { "format", "--line-length", "120", "--target-version", "py313", "--stdin-filename", "$FILENAME", "-" },
      },
      ruff_fix = {
        args = { "check", "--fix", "--line-length", "120", "--target-version", "py313", "--stdin-filename", "$FILENAME", "-" },
      },
      pgformatter = {
        command = "pg_format",
        args = {
          "-B",
          "-W", 50,
          "-u","1",
          "-C",
          "-f", "1",
        },
        stdin = true,
      },
    },

    -- Можно добавить другие опции, если нужно
  },

  -- Конфигурация при загрузке плагина
  config = function(_, opts)
    require("conform").setup(opts)
    -- дополнительные настройки при необходимости
  end,
}

return spec

