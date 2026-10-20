# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

@AGENTS.md

AGENTS.md — authoritative-руководство по этому конфигу; прочитайте его целиком перед правками. Ключевое из него, чтобы не открывать файл зря:

- Это **user config NvChad v2.5** (NvChad подключается как lazy-плагин, не форкается). `lua/options.lua`, `lua/autocmds.lua`, `lua/mappings.lua` начинаются с `require "nvchad.<module>"` и только расширяют дефолты — не удаляйте эти строки.
- Спеки плагинов: один файл на плагин в `lua/plugins/` и `lua/plugins/ai/`; их конфиг-модули — в `lua/configs/`. `lua/custom/python_logger/` — локальный dir-based плагин.
- LSP: новый API `vim.lsp.config` + `vim.lsp.enable` (Neovim 0.11+), не `lspconfig.<server>.setup{}`. mypy — намеренно не LSP, а nvim-lint c mypy из poetry-venv редактируемого проекта; флаги строгости берутся из mypy.ini целевого проекта.
- Lua-стиль: `stylua` (120 колонок, 2 пробела, `AutoPreferDouble`, `call_parentheses = None`). Комментарии часто на русском — подстраивайтесь под язык окружающего кода.
- Тестов и CI нет: проверка — запуск `nvim`, `:checkhealth`, `:messages`, `:lua print(vim.inspect(require("...")))`.
- В `lua/configs/lspconfig.lua` и `lua/scripts.sh` есть абсолютные пути и dev-credentials, привязанные к машине и проекту `tetrika` — они не переносимы, не «чините» и не обобщайте их.
