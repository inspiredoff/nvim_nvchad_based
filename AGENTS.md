# AGENTS.md

Compact guidance for AI agents editing this Neovim config. Every line below is something an agent would likely get wrong without being told.

## What this repo is

NvChad **v2.5 user config** — NvChad is consumed as a lazy plugin (`branch = "v2.5"`, `import = "nvchad.plugins"`), not forked. Do not treat `lua/options.lua`, `lua/autocmds.lua`, or `lua/mappings.lua` as standalone files: each begins with `require "nvchad.<module>"` and only **extends** NvChad's defaults. Dropping that line breaks the base config.

Entry flow (`init.lua`): bootstrap `lazy.nvim` -> `require("lazy").setup` imports `nvchad.plugins` + `plugins` + `plugins/ai` -> `dofile` base46 theme caches -> `require "options"` / `autocmds` / `mappings` (the last inside `vim.schedule`).

- `lua/chadrc.lua` must mirror the structure of NvChad's `nvconfig.lua` (link in file header). Current theme: **`melange`**.
- Plugin specs: one file per plugin in `lua/plugins/` (and `lua/plugins/ai/`); their config modules live in `lua/configs/`. Exception: `lua/plugins/init.lua` is a **grab-bag of several specs** (venv-selector, nvim-lightbulb, outline.nvim, vim-matchup, telescope-fzf-native, NvChad/nvcommunity, tiny-inline-diagnostic).
- `lua/plugins/neo-tree.lua` configures **nvim-tree.lua, not neo-tree** (misleading filename). Dynamic window width from the longest name in cwd.
- `lua/custom/python_logger/` is a **local dir-based plugin** (loaded via `dir = "~/.config/nvim/lua/custom/python_logger"`), not a remote repo.

Completion engine is **nvim-cmp** (`lua/plugins/cmp.lua`: lspkind, ghost text, custom `<Tab>`/`<CR>` mappings). Warning: commit `45eba04` says "switch to blink.cmp", but blink was removed again in v1.8 — do not trust that commit message; there are no blink entries in `lazy-lock.json`.

## Lua style

`.stylua.toml`: 120 columns, 2-space indent, `AutoPreferDouble` quotes, `call_parentheses = None`. Run `stylua` on Lua edits (conform runs it for `lua` ft).

Comments in this repo are frequently written in **Russian** — match the surrounding file's language rather than translating.

## LSP, lint, format gotchas

- LSP uses the **new API** `vim.lsp.config(<name>, {...})` + `vim.lsp.enable(<name>)` (Neovim 0.11+), **not** `lspconfig.<server>.setup{}`. NvChad defaults come from `require("nvchad.configs.lspconfig").defaults()` in `lua/configs/lspconfig.lua`. Enabled servers: `html`, `cssls`, `basedpyright`, `ruff`, `postgres_lsp`, `eslint`, `clangd`, `clang-format`.
- **mypy is intentionally NOT an LSP** (dmypy doesn't implement the LSP protocol — see comment at `lua/configs/lspconfig.lua:42`). Typing is via `basedpyright`; mypy runs through `nvim-lint` using the **target project's poetry venv** mypy (`lua/plugins/lint.lua` dynamically resolves the venv via `utils/poetry_python_path`, caches the resolution per-cwd, and emits a loud `vim.notify` warning if no venv/system mypy is found). Strictness flags are **deliberately absent** from `lua/plugins/lint.lua` — they come from the *target project's* `mypy.ini`. Don't "restore" inline `--strict` / `--disallow-*` flags; they would override and conflict with the project's mypy.ini. Lua is linted via **selene** (`linters_by_ft.lua`); `try_lint` runs on `BufEnter`/`BufWritePost`/`InsertLeave`.
- `conform.nvim` is spec'd in **three places**: twice in `lua/plugins/init.lua` and once in `lua/plugins/conform.lua`. Lazy merges specs; the real formatter config (python `ruff_format`+`ruff_fix` with `--line-length 120 --target-version py313`, sql `pgformatter` via `pg_format -B -W 50 -u 1 -C -f 1`, lua `stylua`) lives in `plugins/conform.lua`. Don't assume `configs/conform.lua` is authoritative — it only sets `lua = { "stylua" }`.
- `lua/scripts.sh` is a tetrika-only "commit migration" helper invoked by `<leader>Tm`; it `sed`s specific lines in `/home/inspiredoff/application/tetrika/...`. Not portable.

## Notable plugin specs an agent should recognize

- `triforce.lua` — gamification (XP per char/line/save, levels, achievements); **also supplies the lualine modules used by the statusline** (`triforce.lualine`: `levels`, `achivments` [sic], `streak`, `session_time` — wired in `lua/chadrc.lua:76-113`). Don't drop those modules from the statusline config. `<leader>tp` opens the profile.
- `lensline.lua` — virtual "lenses" above lines (last author, diagnostics) on `LspAttach`; `<leader>lv` toggles, `<leader>lp` switches profile.
- `rainbow.lua` — rainbow-delimiters.nvim; its highlight groups are linked to theme groups and **resynced on `ColorScheme`** — keep that autocmd when touching themes.
- `nvim-bqf.lua` (better quickfix), `todo.lua` (todo-comments), `lsp-file-operations.lua` (wired to nvim-tree), `nvim-treesitter.lua` (ensure_installed lua/sql/python; incremental selection via `<leader>is`).
- `neogit.lua` — `git_services` point at the internal **`gitlab.corp.mail.ru`** (MR/commit/tree URL templates); diffview.nvim dep (`diff3_mixed` merge tool); integrations diffview + fzf_lua. `process_spinner` is **deliberately disabled** — incompatible with nvim 0.12.0-dev (`nvim_echo` rejects the `source` key).

## Statusline / dashboard

`lua/chadrc.lua`: statusline theme `vscode_colored` with custom triforce lualine modules (see above); Nvdash header is a **function** returning a random ASCII art from `lua/configs/nvdash.lua`, and its footer (greeting, triforce stats, payday countdown, quote, git branch, plugin load time) is built from dynamic functions in that same module — keep those lines short (~<70 display cols): nvdash sizes the whole dashboard by its longest line, and overlong lines break cursor positioning ("Column value outside range"). Also there: `base46.integrations` uses the newer **list-of-strings format** (`{ "neogit", "diffview" }`), not boolean tables; `tabufline.lazyload = false`.

## Build / env requirements

- Runs on **Neovim 0.12.0-dev**. Plugins that go deep into UI/internal APIs can break on it (e.g. neogit `process_spinner`); verify plugin upgrades against this version before pinning in `lazy-lock.json`.
- `avante.nvim` (`lua/plugins/ai/avante.lua`) needs `make` to build and `OPENAI_API_KEY` in the env. It targets an **internal** LLM proxy (`https://ai-proxy.vk.team/v1`), not public OpenAI — a single custom provider `llm_proxy` (inherits openai) with model `glm-5.2`; auto-suggestions are **off** (`behaviour.auto_suggestions = false`). Auto-apply diff, auto-approve tool permissions, and auto-add-current-file are all enabled. Its instructions file is `lua/plugins/ai/avante.md` (mandates Russian responses).
- `gitlab.nvim` needs a **Go** toolchain to build (`gitlab.server.build`); it is pinned to the **`develop`** branch.
- `postgres_lsp` (`lua/configs/lspconfig.lua:45`) has **hardcoded DB credentials** (host/port/user/password for the `tetrika` DB on `localhost:6432`). These are dev-only and machine-specific.

## Hardcoded, non-portable paths

`lua/configs/lspconfig.lua` (basedpyright `extraPaths`: `./app`, `~/application/backend_common`, a specific Poetry venv path under `/home/inspiredoff/.cache/pypoetry/virtualenvs/tetrika-*`) and `lua/scripts.sh` contain absolute paths tied to the `tetrika` project and this machine. Do not assume they generalize to other projects or hosts.

## Keymaps worth knowing

`;`->cmd mode, `jk`->ESC, `q`->close, `gl`->insert Python `logging.error` line (counter-based, `gL` resets), `<C-P>`->LSP signature help, `<leader>k`->hover + document_highlight (debounced CursorMoved highlight), `<leader>ca`->code action, `<leader>o`->outline, `<leader>tp`->triforce profile, `<leader>lv`/`<leader>lp`->lensline, `+`/`-`->increment/decrement, `p`/`P` remapped to **re-indent pasted text** (`lua/autocmds.lua:67-68`), `<leader>g*`->gitsigns/neogit/diffview/gitlab (`<leader>gN`->Neogit in file's dir, `<leader>gD`->DiffviewFileHistory, `<leader>gm`->gitlab choose_merge_request), `<leader>T*`->neotest, `<leader>vs`/`<leader>vc`->VenvSelect, `<leader>is`->treesitter incremental selection.

`neotest` (`<leader>Tr`) runs **pytest** for the *project being edited*, not for this config. Its adapter is configured with `--log-cli-level=ERROR -vv` and disables `no:warnings`.

## Autocmd gotchas

`lua/autocmds.lua`: BufWritePre appends a trailing newline to files — the "disappearing" final empty line is intentional, don't "fix" it; deleting the last unnamed buffer reopens Nvdash; CursorMoved runs a debounced (300 ms) `document_highlight` + `clear_references`.

## Verifying changes

No automated tests or CI exist for this config. Verify by:

1. Opening `nvim` — startup errors surface immediately. Use `:checkhealth` and `:messages` for diagnostics.
2. For a specific plugin, `:lua print(vim.inspect(require("<module>")))` confirms config applied (e.g. `require("lint").linters.mypy`).
3. `nvim-lint` diagnostics render via `vim.diagnostic` (tiny-inline-diagnostic.nvim + gutter signs), **not** `:messages`. tiny-inline-diagnostic loads on `LspAttach`, so inline text requires an LSP to be attached to the buffer.

## Git

Single `main` branch -> `github.com/inspiredoff/nvim_nvchad_based.git`. Commit style is mixed: conventional `feat:`/`fix:`/`chore:` preferred but not enforced; plain version tags (`config_v1.7`) also appear.
