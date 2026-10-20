---@type NvPluginSpec
local spec = {
  "NeogitOrg/neogit",
  cmd = "Neogit",
  ft = { "diff" },
  dependencies = {
    {
      "sindrets/diffview.nvim",
      cmd = { "DiffviewOpen", "DiffviewFileHistory", "DiffviewClose" },
      opts = {
        enhanced_diff_hl = true,
        view = {
          merge_tool = {
            -- Config for conflicted files in diff views during a merge or rebase.
            layout = "diff3_mixed",
            disable_diagnostics = true, -- Temporarily disable diagnostics for diff buffers while in the view.
            winbar_info = true, -- See |diffview-config-view.x.winbar_info|
          },
        },
      },
    },
  },

  opts = {
    signs = { section = { "", "" }, item = { "", "" } },
    -- process_spinner = true, -- несовместим с текущей nvim 0.12.0-dev: nvim_echo не принимает key 'source' (спиннер.lua:69)
    auto_show_console_on = "error", -- консоль показывать только при ошибке
    commit_date_format = "%d.%m %H:%M", -- компактные даты в логе/статусе
    -- внутренний GitLab: ссылки на коммиты (o в commit view) и создание MR
    git_services = {
      ["gitlab.corp.mail.ru"] = {
        pull_request = "https://gitlab.corp.mail.ru/${owner}/${repository}/merge_requests/new?merge_request[source_branch]=${branch_name}",
        commit = "https://gitlab.corp.mail.ru/${owner}/${repository}/-/commit/${oid}",
        tree = "https://gitlab.corp.mail.ru/${owner}/${repository}/-/tree/${branch_name}",
      },
    },
    integrations = { diffview = true, fzf_lua = true },
  },
  config = function(_, opts)
    require("neogit").setup(opts)
    dofile(vim.g.base46_cache .. "git")
    dofile(vim.g.base46_cache .. "neogit")
  end,
}

return spec
