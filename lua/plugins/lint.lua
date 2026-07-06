---@type NvPluginSpec
local spec = {
  -- Название плагина или модуля
  "mfussenegger/nvim-lint",

  -- Не указываем команду, так как он запускается автоматически
  cmd = nil,

  -- Можно указать файлы типа, для которых активен lint (опционально)
  ft = { "lua", "python"},

  -- Опции для настройки lint
  opts = {
    linters_by_ft = {
      lua = { "selene" },
      python = { "ruff", "mypy" },
    },

    -- аргументы для luacheck (можно вынести в opts или оставить внутри)
    -- Обратите внимание, что если нужно переопределить args, лучше делать внутри opts
    -- или через require("lint").linters.luacheck.args
    -- В данном случае, сделаем внутри opts:
    linters = {
      mypy = {
        args = {
          "run",
          "--timeout",
          "50000",
          "--",
          "--show-column-numbers",
          "--show-error-end",
          "--hide-error-context",
          "--no-color-output",
          "--no-error-summary",
          "--no-pretty",
          "--explicit-package-bases",
          "--mypy-path",
          "app",
        },
      },
      luacheck = {
        args = {
          "--globals",
          "love",
          "vim",
          "--formatter",
          "plain",
          "--codes",
          "--ranges",
          "-",
        },
      },
    },
  },

  -- Конфигурация, которая вызывается при инициализации плагина
  config = function(_, opts)
    require("lint").linters_by_ft = opts.linters_by_ft

    -- Настройка args для luacheck
    if opts.linters and opts.linters.dmypy and opts.linters.dmypy.args then
      require("lint").linters.mypy.args = opts.linters.dmypy.args
    end

    if opts.linters and opts.linters.luacheck and opts.linters.luacheck.args then
      require("lint").linters.luacheck.args = opts.linters.luacheck.args
    end

    -- Автоматический запуск lint при событиях
    vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
      callback = function()
        require("lint").try_lint()
      end,
    })
  end,
}

return spec

