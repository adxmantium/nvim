-- see: https://github.com/mason-org/mason-lspconfig.nvim
return {
  "mason-org/mason.nvim",                -- plugin for a package manager for managing LSPs, linters, & formatters
  event = { "BufReadPre", "BufNewFile" }, -- lazy load this on buffer read
  dependencies = {
    "mason-org/mason-lspconfig.nvim",
  },
  config = function()
    require("mason").setup({
      ui = {
        icons = {
          package_installed = "✓",
          package_pending = "➜",
          package_uninstalled = "✗",
        },
      },
    })

    require("mason-lspconfig").setup({
      -- tsc and oxlint are not here: each project runs its own from node_modules/.bin
      ensure_installed = {
        "ts_ls",
        "html",
        "lua_ls",
        "gopls",
        "intelephense",
        "tailwindcss",
      },
      -- lspconfig.lua's vim.lsp.enable list decides which servers run
      automatic_enable = false,
    })
  end,
}
