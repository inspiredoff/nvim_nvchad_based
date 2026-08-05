---@type NvPluginSpec
local specs = {
  "yetone/avante.nvim",
  build = "make",
  event = "VeryLazy",
  version = false,

  dependencies = {
    "nvim-lua/plenary.nvim",
    "MunifTanjim/nui.nvim",
    "saghen/blink.compat",
    "folke/snacks.nvim",
    "nvim-tree/nvim-web-devicons",
    "ibhagwan/fzf-lua",
    {
      "HakonHarnes/img-clip.nvim",
      event = "VeryLazy",
      opts = {
        default = {
          embed_image_as_base64 = false,
          prompt_for_file_name = false,
          drag_and_drop = {
            insert_mode = true,
          },
          use_absolute_path = true,
        },
      },
    },
    {
      "MeanderingProgrammer/render-markdown.nvim",
      opts = {
        file_types = { "markdown", "Avante" },
      },
      ft = { "markdown", "Avante" },
    },
  },

  ---@module 'avante'
  ---@type avante.Config
  opts = {
    instructions_file = "avante.md",
    provider = "llm_proxy",
    auto_suggestions_provider = "llm_proxy_suggest",
    providers = {
      openai = {
        hide_in_model_selector = true,
      },
      llm_proxy = {
        __inherited_from = "openai",
        endpoint = "https://ai-proxy.vk.team/v1",
        model = "glm-5.2",
        api_key_name = "OPENAI_API_KEY",
        hide_in_model_selector = false,
        extra_request_body = {
          temperature = 0.75,
          max_tokens = 16384,
        },
      },
      llm_proxy_suggest = {
        __inherited_from = "openai",
        endpoint = "https://ai-proxy.vk.team/v1",
        model = "deepseek-v4-flash",
        api_key_name = "OPENAI_API_KEY",
        hide_in_model_selector = true,
        extra_request_body = {
          temperature = 0.1,
          max_tokens = 4096,
        },
      },
    },

    input = {
      provider = "native",
    },
    selector = {
      provider = "telescope",
      provider_opts = {},
      exclude_auto_select = {},
    },
    behaviour = {
      auto_suggestions = true,
      minimize_diff = true,
      auto_focus_on_diff_view = true,
      confirmation_ui_style = "popup",
      auto_apply_diff_after_generation = true,
      enable_token_counting = true,
      auto_add_current_file = true,
      support_paste_from_clipboard = true,
      auto_check_diagnostics = true,
      auto_approve_tool_permissions = true,
    },
    windows = {
      position = "right",
      wrap = true,
      width = 30,

      sidebar_header = {
        enabled = true,
        align = "center",
        rounded = true,
      },

      spinner = {
        editing = { "⡀", "⠄", ... },
        generating = { "·", "✢", "✳", ... },
        thinking = { "🤯", "🙄" },
      },

      input = {
        prefix = "> ",
        height = 15,
      },
    },
  },
  config = function(_, opts)
    require("avante").setup(opts)
  end,
}
return specs

