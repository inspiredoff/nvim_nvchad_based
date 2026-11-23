-- This file needs to have same structure as nvconfig.lua
-- https://github.com/NvChad/ui/blob/v3.0/lua/nvconfig.lua
-- Please read that file to know all available options :(

---@type ChadrcConfig
local M = {}

M.base46 = {
  theme = "carbonfox",

  hl_override = {
    Comment = { italic = true },
    ["@comment"] = { italic = true },
  },
  -- hl_add (в отличие от hl_override) применяется безусловно — мерджится прямо
  -- в defaults-интеграцию base46; hl_override действует только на группы,
  -- уже существующие в теме, а @*.sql там нет.
  -- SQL-подсветка (в т.ч. в инъекциях внутри Python-строк): языко-специфичные
  -- группы @*.sql имеют приоритет над общими @* и не трогают подсветку Python.
  -- Имена цветов — из палитры melange (base_30 в base46/themes/melange.lua)
  hl_add = {
    ["@keyword.sql"] = { fg = "yellow" }, -- SELECT, FROM, WHERE, ...
    ["@keyword.operator.sql"] = { fg = "yellow" }, -- IN, AND, OR, UNION, ...
    ["@type.sql"] = { fg = "orange" }, -- имена таблиц, CTE
    ["@type.builtin.sql"] = { fg = "orange" }, -- int, text, timestamp, ...
    ["@string.sql"] = { fg = "cyan" }, -- строковые литералы
  },
  transparency = false,

  -- формат — массив имён (ipairs в base46): telescope/lsp/cmp и т.п. уже в фиксированном списке,
  -- здесь нужны только те, которых там нет
  integrations = { "neogit", "diffview" },
}

M.nvdash = {
  load_on_startup = true,
  -- случайный ASCII-арт при каждом открытии дашборда (арты — в lua/configs/nvdash.lua)
  header = function()
    return require("configs.nvdash").header()
  end,
  buttons = {
    { txt = "  Find File", keys = "ff", cmd = "Telescope find_files" },
    { txt = "  Recent Files", keys = "fo", cmd = "Telescope oldfiles" },
    { txt = "󰈭  Find Word", keys = "fw", cmd = "Telescope live_grep" },
    { txt = "󱥚  Themes", keys = "th", cmd = ":lua require('nvchad.themes').open()" },
    { txt = "  Mappings", keys = "ch", cmd = "NvCheatsheet" },
    { txt = "  Neogit", keys = "gr", cmd = "Neogit" },
    { txt = " Gitlab mr", keys = "gm", cmd = ":lua require('gitlab').choose_merge_request()" },

    -- статистика triforce и цитата дня — функции в lua/configs/nvdash.lua
    -- (приветствие, дата и прогресс до зарплаты уехали в header-блок)
    { txt = function() return require("configs.nvdash").triforce_stats() end, hl = "NvDashFooter", no_gap = true, content = "fit" },
    { txt = function() return require("configs.nvdash").quote() end, hl = "NvDashFooter", no_gap = true, content = "fit" },

    { txt = "─", hl = "NvDashFooter", no_gap = true, rep = true },

    {
      txt = function()
        -- Get current Git branch name
        local branch = "main" -- default fallback
        local handle = io.popen "git rev-parse --abbrev-ref HEAD 2>/dev/null"
        if handle then
          local result = handle:read "*a"
          handle:close()
          if result and result ~= "" then
            branch = string.gsub(result, "\n$", "")
          end
        end
        return "  " .. branch
      end,
      hl = "NvDashFooter",
      no_gap = true,
      content = "fit",
    },

    {
      txt = function()
        local stats = require("lazy").stats()
        local ms = math.floor(stats.startuptime) .. " ms"
        return "  Loaded " .. stats.loaded .. "/" .. stats.count .. " plugins in " .. ms
      end,
      hl = "NvDashFooter",
      no_gap = true,
      content = "fit",
    },
  },
}
M.ui = {
  tabufline = {
    lazyload = false,
  },

  cmp = {
    style = "atom_colored",
  },
  statusline = {
    theme = "vscode_colored",
    order = {
      "mode",
      "file",
      "git",
      "%=",
      "lsp_msg",
      "%=",
      "diagnostics",
      "lsp",
      "session_time",
      "streak",
      "achivments",
      "levels",
      "cwd",
    },
    modules = {
      levels = function()
        return " "
          .. require("triforce.lualine").level {
            show_bar = true,
            -- show_xp = true,
            bar_length = 4,
          }
          .. " "
      end,
      achivments = function()
        return " " .. require("triforce.lualine").achievements()
      end,
      streak = function()
        return " " .. require("triforce.lualine").streak {}
      end,
      session_time = function()
        return require("triforce.lualine").session_time {
          icon = "",
          format = "short",
        }
      end,
    },
  },
}

return M

