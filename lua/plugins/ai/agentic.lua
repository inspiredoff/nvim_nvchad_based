-- AI-чат поверх Agent Client Protocol: agentic — только UI, «мозг» — внешний CLI-агент.
-- Провайдер claude-agent-acp оборачивает уже установленный claude CLI: логин, прокси и
-- MCP-серверы переиспользуются из терминальной конфигурации, ключей в env nvim не нужно.
-- Адаптер ставится отдельно (плагин намеренно не управляет бинарниками):
--   npm install -g @agentclientprotocol/claude-agent-acp
---@type NvPluginSpec
local spec = {
  "carlos-algms/agentic.nvim",

  opts = {
    provider = "claude-agent-acp",
    -- сессии, запущенные в терминале, подхватываются :lua require("agentic").restore_session()
  },

  keys = {
    { "<leader>aa", function() require("agentic").toggle() end, mode = { "n", "v" }, desc = "AI toggle chat" },
    { "<leader>an", function() require("agentic").new_session() end, mode = { "n", "v" }, desc = "AI new session" },
    { "<leader>ar", function() require("agentic").restore_session() end, mode = { "n", "v" }, desc = "AI restore session" },
    {
      "<leader>af",
      function() require("agentic").add_selection_or_file_to_context() end,
      mode = { "n", "v" },
      desc = "AI add file/selection to context",
    },
    { "<leader>ad", function() require("agentic").add_current_line_diagnostics() end, mode = { "n" }, desc = "AI add line diagnostic" },
    { "<leader>aD", function() require("agentic").add_buffer_diagnostics() end, mode = { "n" }, desc = "AI add buffer diagnostics" },
  },
}
return spec
