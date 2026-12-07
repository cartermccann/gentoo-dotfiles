-- atlas-only (not in nix-config): on kronos every LSP/formatter comes from
-- home/neovim.nix. Gentoo has no equivalent, so Mason installs them into
-- stdpath("data")/mason and appends its bin dir to PATH. lua/lsp.lua still
-- enables only servers whose binary is on PATH, so nothing else changes.
-- PATH = "append": system binaries (rust-analyzer, clangd) win over Mason's.
-- Skipped: jdtls (no java), elixir-ls (no elixir), nixd/nixfmt (no nix).
return {
  {
    "mason-org/mason.nvim",
    lazy = false,
    priority = 900,
    cmd = "Mason",
    opts = { PATH = "append", ui = { border = "single" } },
  },
  {
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    lazy = false,
    dependencies = { "mason-org/mason.nvim" },
    opts = {
      ensure_installed = {
        -- language servers
        "vtsls", "tailwindcss-language-server", "json-lsp", "css-lsp", "html-lsp",
        "eslint-lsp", "pyright", "ruff", "gopls", "lua-language-server", "zls",
        "bash-language-server", "yaml-language-server", "taplo", "marksman",
        -- formatters (conform.nvim)
        "stylua", "prettierd", "shfmt", "gofumpt",
        -- nvim-treesitter main branch compiles parsers with it
        "tree-sitter-cli",
      },
    },
  },
}
