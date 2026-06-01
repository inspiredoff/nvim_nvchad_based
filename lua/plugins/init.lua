return {
  {
    "stevearc/conform.nvim",
    -- event = 'BufWritePre', -- uncomment for format on save
    opts = require "configs.conform",
  },

  -- These are some examples, uncomment them if you want to see them work!
  {
    "neovim/nvim-lspconfig",
    config = function()
      require "configs.lspconfig"
    end,
  },
  {
    "nvim-telescope/telescope.nvim",
    dependencies = {
      { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
    },
  },

  {
    "NeogitOrg/neogit",
    dependencies = {
      "nvim-lua/plenary.nvim", -- required
      "sindrets/diffview.nvim", -- optional - Diff integration

      -- Only one of these is needed.
      "nvim-telescope/telescope.nvim", -- optional
      "ibhagwan/fzf-lua", -- optional
      "echasnovski/mini.pick", -- optional
      "folke/snacks.nvim", -- optional
    },
  },

  {
    "rachartier/tiny-inline-diagnostic.nvim",
    event = "LspAttach", -- Or `LspAttach`
    priority = 1000, -- needs to be loaded in first
    config = function()
      require("tiny-inline-diagnostic").setup {
        preset = "powerline",
        -- transparent_bg = true,
        options = {
          show_source = {
            enabled = true,
          },
        },
      }
      vim.diagnostic.config { virtual_text = false }
    end,
  },
  {
    "linux-cultist/venv-selector.nvim",
    dependencies = { "neovim/nvim-lspconfig", "nvim-telescope/telescope.nvim", "mfussenegger/nvim-dap-python" },
    opts = {
      -- Your options go here
      name = "venv",
      auto_refresh = false,
    },
    event = "VeryLazy", -- Optional: needed only if you want to type `:VenvSelect` without a keymapping
    keys = {
      -- Keymap to open VenvSelector to pick a venv.
      { "<leader>vs", "<cmd>VenvSelect<cr>" },
      -- Keymap to retrieve the venv from a cache (the one previously used for the same project directory).
      { "<leader>vc", "<cmd>VenvSelectCached<cr>" },
    },
  },

  { import = "nvchad.blink.lazyspec" },

  {
    "stevearc/conform.nvim",
    event = "BufWritePre",
    config = function()
      require "configs.conform"
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter",
    "nvim-treesitter/nvim-treesitter-textobjects",
  },
  -- {
  --   "oribarilan/lensline.nvim",
  --   tag = "2.0.0", -- or: branch = 'release/2.x' for latest non-breaking updates
  --   event = "LspAttach",
  --   config = function()
  --     require("lensline").setup {
  --       profiles = {
  --         {
  --           name = "colorful",
  --           providers = {
  --             { name = "usages", enabled = true, highlight = "Function" },
  --             { name = "last_author", enabled = true, highlight = "String" },
  --           },
  --           style = {
  --             highlight = "Comment", -- fallback for providers without a highlight
  --           },
  --         },
  --       },
  --     }
  --   end,
  -- },
  {
    "kosayoda/nvim-lightbulb",
    config = function()
      require("nvim-lightbulb").setup {
        code_lenses = true,
        autocmd = { enabled = true },
        sign = { enabled = true },
        float = { enabled = true },
      }
    end,
  },
  "NvChad/nvcommunity",
  {
    "hedyhli/outline.nvim",
    lazy = true,
    cmd = { "Outline", "OutlineOpen" },
    keys = { -- Example mapping to toggle outline
      { "<leader>o", "<cmd>Outline<CR>", desc = "Toggle outline" },
    },
    opts = {
      -- Your setup opts here
    },
  },
  {
    dir = "~/.config/nvim/lua/custom/python_logger", -- Укажите полный путь
    lazy = true, -- Загружать сразу при запуске
    config = function()
      require "custom.python_logger" -- Подключаем логику
    end,
  },
  {
    "andymass/vim-matchup",
    event = "BufReadPost",
    init = function()
      vim.g.matchup_matchparen_offscreen = { method = "popup" }
    end,
  },
}

