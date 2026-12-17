# 0006. Neovim: native vim.lsp.config + mason, snacks for navigation

- **Status:** accepted
- **Date:** 2026-12-16

## Context
The Neovim config is hand-built (after leaving AstroNvim) and targets Neovim
0.11+ (currently 0.13). LSP-related keymaps used to be defined twice: snacks
pickers globally, and plain `vim.lsp.buf.*` buffer-locally in `LspAttach`. The
buffer-local ones won silently, so the pickers never ran.

## Decision
- Servers: `vim.lsp.config(...)` in `plugins/lsp.lua`. mason-lspconfig installs
  them and enables them automatically. `jdtls` is excluded and started by
  nvim-jdtls from `ftplugin/java.lua` (it needs a per-project workspace).
- Formatters: conform.nvim (format on save). mason-tool-installer installs the
  binaries that aren't LSP servers.
- Navigation (`gd gD gr gI gy`, symbols, diagnostics lists) belongs to
  **snacks pickers**. `LspAttach` only adds `K`, `<leader>rn`, `<leader>ca`, `[d`/`]d`.
- There's exactly one mason spec (`mason-org/mason.nvim`). Other specs depend on
  it by that name.
- Treesitter (main branch) installs parsers for every language used and starts
  highlighting for any filetype that has a parser.

## Consequences
New keymaps: check snacks.lua first. A new language means a server in
`ensure_installed`, a parser in `treesitter.lua`, and a formatter in `conform.lua`.
