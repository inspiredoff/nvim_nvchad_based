---@type NvPluginSpec
local spec = {
  "hrsh7th/nvim-cmp",
  dependencies = { "onsails/lspkind.nvim" },

  opts = {
    sources = {
      { name = "nvim_lsp", priority = 1000 },
      { name = "luasnip", priority = 750 },
      { name = "buffer", priority = 500 },
      { name = "async_path", priority = 400 },
      { name = "nvim_lua", priority = 300 },
    },

    -- noselect: ничего не выбрано до явного выбора
    completion = { completeopt = "menu,menuone,noselect" },
    preselect = "None",

    performance = {
      fetching_timeout = 500,
      debounce = 60,
      max_view_entries = 15,
    },
  },

  config = function(_, opts)
    local cmp = require "cmp"

    -- перед курсором есть слово (не пробел) — можно открыть меню вручную
    local has_words_before = function()
      local _, col = unpack(vim.api.nvim_win_get_cursor(0))
      return col ~= 0 and vim.api.nvim_get_current_line():sub(1, col):match "%S" ~= nil
    end

    -- Enter подтверждает только явно выбранный элемент
    opts.mapping["<CR>"] = cmp.mapping.confirm { select = false }

    -- Tab: меню → luasnip → открыть меню поверх ghost text → fallback
    opts.mapping["<Tab>"] = cmp.mapping(function(fallback)
      local luasnip = require "luasnip"
      if cmp.visible() then
        cmp.select_next_item()
      elseif luasnip.expand_or_jumpable() then
        luasnip.expand_or_jump()
      elseif has_words_before() then
        cmp.complete()
      else
        fallback()
      end
    end, { "i", "s" })

    -- инлайн-превью первого кандидата прямо в буфере
    opts.experimental = { ghost_text = { hl_group = "CmpGhostText" } }

    -- бордеры в стиле остальных float-окон (hl-группы из base46)
    opts.window = {
      completion = cmp.config.window.bordered {
        winhighlight = "Normal:CmpPmenu,FloatBorder:CmpBorder,CursorLine:CmpSel,Search:None",
      },
      documentation = cmp.config.window.bordered {
        winhighlight = "Normal:CmpDoc,FloatBorder:CmpDocBorder,CursorLine:CmpDoc,Search:None",
      },
    }

    -- lspkind: иконка + имя вида + короткая метка источника
    opts.formatting = {
      format = require("lspkind").cmp_format {
        mode = "symbol_text",
        maxwidth = 50,
        ellipsis_char = "…",
        before = function(entry, vim_item)
          vim_item.menu = ({
            nvim_lsp = "[LSP]",
            luasnip = "[Snip]",
            buffer = "[Buf]",
            async_path = "[Path]",
            nvim_lua = "[Lua]",
          })[entry.source.name] or ("[" .. entry.source.name .. "]")
          return vim_item
        end,
      },
    }

    cmp.setup(opts)
  end,
}

return spec
