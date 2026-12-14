-- main branch: parsers come from nvim-treesitter, highlighting and selection are
-- built into Neovim. Needs the tree-sitter CLI (brew install tree-sitter-cli).
return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false, -- does not support lazy-loading
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter").install({
        "json",
        "javascript",
        "typescript",
        "jsdoc",
        "tsx",
        "yaml",
        "html",
        "css",
        "markdown",
        "markdown_inline",
        "bash",
        "lua",
        "vim",
        "vimdoc",
        "gitignore",
        "gitcommit",
        "go",
        "php",
        "phpdoc",
      })

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("treesitter_start", { clear = true }),
        callback = function(args)
          if pcall(vim.treesitter.start, args.buf) then
            vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })

      -- incremental selection, on top of the built-in Visual-mode an/in
      vim.keymap.set("n", "<C-space>", "van", { remap = true, desc = "Start incremental selection" })
      vim.keymap.set("x", "<C-space>", "an", { remap = true, desc = "Grow selection to parent node" })
      vim.keymap.set("x", "<bs>", "in", { remap = true, desc = "Shrink selection to child node" })
    end,
  },
}
