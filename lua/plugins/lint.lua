---@type NvPluginSpec
local spec = {
  -- Название плагина или модуля
  "mfussenegger/nvim-lint",

  -- Не указываем команду, так как он запускается автоматически
  cmd = nil,

  -- Можно указать файлы типа, для которых активен lint (опционально)
  ft = { "lua", "python" },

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
          "--show-column-numbers",
          "--show-error-end",
          "--hide-error-context",
          "--no-color-output",
          "--no-error-summary",
          "--no-pretty",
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

    if opts.linters and opts.linters.mypy and opts.linters.mypy.args then
      require("lint").linters.mypy.args = opts.linters.mypy.args
    end

    if opts.linters and opts.linters.luacheck and opts.linters.luacheck.args then
      require("lint").linters.luacheck.args = opts.linters.luacheck.args
    end

    -- Динамически находим mypy из poetry venv проекта
    local cached_mypy_cmd = nil
    local cached_cwd = nil

    local function update_mypy_cmd()
      local cwd = vim.fn.getcwd()
      if cached_mypy_cmd and cached_cwd == cwd then
        return
      end
      cached_cwd = cwd

      local python_path = require("utils.poetry_python_path").get_poetry_python_path()
      if python_path then
        local mypy_path = python_path:gsub("/bin/python$", "/bin/mypy")
        if vim.fn.executable(mypy_path) == 1 then
          cached_mypy_cmd = mypy_path
          require("lint").linters.mypy.cmd = cached_mypy_cmd
          return
        end
      end
      cached_mypy_cmd = "mypy"
      require("lint").linters.mypy.cmd = cached_mypy_cmd
      -- Громкий отказ вместо немого: если и venv-mypy, и системный mypy недоступны,
      -- диагностика mypy просто исчезнет без объяснений
      if vim.fn.executable(cached_mypy_cmd) ~= 1 then
        vim.notify(
          "mypy: poetry venv не найден, системный mypy тоже недоступен — mypy-линтинг отключён",
          vim.log.levels.WARN
        )
      end
    end

    update_mypy_cmd()

    -- Автоматический запуск lint при событиях
    vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "InsertLeave" }, {
      callback = function()
        update_mypy_cmd()
        require("lint").try_lint()
      end,
    })
  end,
}

return spec
