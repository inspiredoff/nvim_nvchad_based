# AGENTS.md

Compact guidance for AI agents editing this Neovim config. Every line below is something an agent would likely get wrong without being told.

## What this repo is

NvChad **v2.5 user config** — NvChad is consumed as a lazy plugin (`branch = "v2.5"`, `import = "nvchad.plugins"`), not forked. Do not treat `lua/options.lua`, `lua/autocmds.lua`, or `lua/mappings.lua` as standalone files: each begins with `require "nvchad.<module>"` and only **extends** NvChad's defaults. Dropping that line breaks the base config.

Entry flow (`init.lua`): bootstrap `lazy.nvim` -> `require("lazy").setup` imports `nvchad.plugins` + `plugins` + `plugins/ai` -> `dofile` base46 theme caches -> `require "options"` / `autocmds` / `mappings` (the last inside `vim.schedule`).

- `lua/chadrc.lua` must mirror the structure of NvChad's `nvconfig.lua` (link in file header).
- Plugin specs: one file per plugin in `lua/plugins/` (and `lua/plugins/ai/`); their config modules live in `lua/configs/`.
- `lua/custom/python_logger/` is a **local dir-based plugin** (loaded via `dir = "~/.config/nvim/lua/custom/python_logger"`), not a remote repo.

## Lua style

`.stylua.toml`: 120 columns, 2-space indent, `AutoPreferDouble` quotes, `call_parentheses = None`. Run `stylua` on Lua edits (conform runs it for `lua` ft).

Comments in this repo are frequently written in **Russian** — match the surrounding file's language rather than translating.

## LSP, lint, format gotchas

- LSP uses the **new API** `vim.lsp.config(<name>, {...})` + `vim.lsp.enable(<name>)` (Neovim 0.11+), **not** `lspconfig.<server>.setup{}`. NvChad defaults come from `require("nvchad.configs.lspconfig").defaults()` in `lua/configs/lspconfig.lua`. Enabled servers: `html`, `cssls`, `basedpyright`, `ruff`, `postgres_lsp`, `eslint`, `clangd`, `clang-format`.
- **mypy is intentionally NOT an LSP** (dmypy doesn't implement the LSP protocol — see comment at `lua/configs/lspconfig.lua:42`). Typing is via `basedpyright`; mypy runs through `nvim-lint` using the **target project's poetry venv** mypy (`lua/plugins/lint.lua` dynamically resolves the venv via `utils/poetry_python_path`). Strictness flags are **deliberately absent** from `lua/plugins/lint.lua` — they come from the *target project's* `mypy.ini`. Don't "restore" inline `--strict` / `--disallow-*` flags; they would override and conflict with the project's mypy.ini.
- `conform.nvim` is spec'd in **both** `lua/plugins/init.lua` and `lua/plugins/conform.lua`. Lazy merges specs; the real formatter config (python `ruff_format`+`ruff_fix` line 120 py313, sql `pg_format`, lua `stylua`) lives in `plugins/conform.lua`. Don't assume `configs/conform.lua` is authoritative — it only sets `lua = { "stylua" }`.
- `lua/scripts.sh` is a tetrika-only "commit migration" helper invoked by `<leader>Tm`; it `sed`s specific lines in `/home/inspiredoff/application/tetrika/...`. Not portable.

## Build / env requirements

- `avante.nvim` (`lua/plugins/ai/avante.lua`) needs `make` to build and `OPENAI_API_KEY` in the env. It targets an **internal** LLM proxy (`https://ai-proxy.vk.team/v1`), not public OpenAI — models `glm-5.2` (main) and `deepseek-v4-flash` (suggestions). Its instructions file is `lua/plugins/ai/avante.md` (mandates Russian responses).
- `gitlab.nvim` needs a **Go** toolchain to build (`gitlab.server.build`).
- `postgres_lsp` (`lua/configs/lspconfig.lua:45`) has **hardcoded DB credentials** (host/port/user/password for the `tetrika` DB on `localhost:6432`). These are dev-only and machine-specific.

## Hardcoded, non-portable paths

`lua/configs/lspconfig.lua` (basedpyright `extraPaths`: `./app`, `~/application/backend_common`, a specific Poetry venv path under `/home/inspiredoff/.cache/pypoetry/virtualenvs/tetrika-*`) and `lua/scripts.sh` contain absolute paths tied to the `tetrika` project and this machine. Do not assume they generalize to other projects or hosts.

## Verifying changes

No automated tests or CI exist for this config. Verify by:

1. Opening `nvim` — startup errors surface immediately. Use `:checkhealth` and `:messages` for diagnostics.
2. For a specific plugin, `:lua print(vim.inspect(require("<module>")))` confirms config applied (e.g. `require("lint").linters.mypy`).
3. `nvim-lint` diagnostics render via `vim.diagnostic` (tiny-inline-diagnostic.nvim + gutter signs), **not** `:messages`. tiny-inline-diagnostic loads on `LspAttach`, so inline text requires an LSP to be attached to the buffer.

Keymaps worth knowing: `;`->cmd mode, `jk`->ESC, `gl`->insert Python `logging.error` line (counter-based, `gL` resets), `<leader>g*`->gitsigns/neogit/gitlab, `<leader>T*`->neotest, `<leader>vs`->VenvSelect.

`neotest` (`<leader>Tr`) runs **pytest** for the *project being edited*, not for this config. Its adapter is configured with `--log-cli-level=ERROR -vv` and disables `no:warnings`.

## Git

Single `main` branch -> `github.com/inspiredoff/nvim_nvchad_based.git`. Commit style is mixed: conventional `feat:`/`fix:`/`chore:` preferred but not enforced; plain version tags (`config_v1.7`) also appear.
