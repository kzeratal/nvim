# AGENTS.md

Personal Neovim config (Lua, lazy.nvim, Neovim >= 0.12). Used mainly on Linux, sometimes on Windows.

## Toolchain

- External tools the config shells out to: `rg` (grepprg, fzf-lua grep), `fzf`, `bat` (fzf-lua preview), `gcc` and `tree-sitter-cli` >= 0.26.1 (parser builds), Node.js >= 18 (some LSP servers).
- LSP servers and formatters come from Mason. Don't install them system-wide or hardcode their paths.
- If `node` on PATH is older than 18, `lua/configs/options.lua` falls back to the newest nvm version under `~/.nvm`.

## Structure

- `init.lua` requires `lua/configs/*` in order. `configs.keymaps` sets the leader and must stay first; `configs.lazy` must stay last.
- `lua/plugins/`: one lazy.nvim spec per file, auto-imported. Add new plugins as new files.
- LSP servers: the `servers` table in `lua/plugins/lsp.lua` (installed by mason-lspconfig, enabled with `vim.lsp.config`/`vim.lsp.enable`).
- Formatters: `lua/plugins/conform.lua`, and also `ensure_installed` in `lua/plugins/installer.lua`.
- Treesitter uses the nvim-treesitter `main` branch API (`require("nvim-treesitter").install`), not `configs.setup`.
- Colors are hand-written in `lua/configs/colors.lua`. Reuse the palette table `c` instead of new hex literals.

## Conventions

- snake_case for locals and functions.
- Formatting is handled by StyLua: `stylua --config-path style/.stylua.toml .`

## Intentional behaviour, don't "fix"

- Vertical motions and jumps keep the cursor centered (see `lua/configs/keymaps.lua`, `lua/configs/autocmds.lua`). New motion mappings should do the same.
- C/C++ uses kernel style (tabs, width 8) via a `FileType` autocmd, overriding the global 4 spaces.

## Validate

There are no tests. After a change:

```bash
stylua --check --config-path style/.stylua.toml <changed files>   # format check
nvim --headless +qa                                               # startup errors
nvim --headless "+Lazy! sync" +qa                                 # only after adding/removing plugins
```

## Gotchas

- `lazy-lock.json` is gitignored, so plugin versions float. A break after `Lazy sync` may be upstream, not the config.
- The first start blocks while treesitter parsers compile (`:wait(300000)` in `lua/plugins/treesitters.lua`).

## Git

- Conventional Commits: `feat:`, `fix:`, `chore:`, short and lowercase, e.g. `feat: center visual-mode movement`.
- Commit straight to `main`. There is no CI and there are no pre-commit hooks.
- Don't commit `lazy-lock.json` (gitignored).
