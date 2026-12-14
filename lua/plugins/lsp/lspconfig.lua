-- Server defaults come from nvim-lspconfig's lsp/*.lua; vim.lsp.config below only
-- layers overrides on top. See :help lsp-config.
return {
  "neovim/nvim-lspconfig",
  event = { "BufReadPre", "BufNewFile" },
  dependencies = {
    "hrsh7th/cmp-nvim-lsp",
    { "antosha417/nvim-lsp-file-operations", config = true },
  },
  config = function()
    vim.api.nvim_create_autocmd("LspAttach", {
      group = vim.api.nvim_create_augroup("lsp_keymaps", { clear = true }),
      callback = function(args)
        local function map(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buf = args.buf, silent = true, desc = desc })
        end

        map("n", "gR", "<cmd>Telescope lsp_references<CR>", "Show LSP references")
        map("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
        map("n", "gd", "<cmd>Telescope lsp_definitions<CR>", "Show LSP definitions")
        map("n", "gi", "<cmd>Telescope lsp_implementations<CR>", "Show LSP implementations")
        map("n", "gt", "<cmd>Telescope lsp_type_definitions<CR>", "Show LSP type definitions")
        map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, "See available code actions")
        map("n", "<leader>rn", vim.lsp.buf.rename, "Smart rename")
        map("n", "<leader>D", "<cmd>Telescope diagnostics bufnr=0<CR>", "Show buffer diagnostics")
        map("n", "<leader>d", vim.diagnostic.open_float, "Show line diagnostics")
        map("n", "<leader>rs", "<cmd>lsp restart<CR>", "Restart LSP")
      end,
    })

    vim.diagnostic.config({
      virtual_text = true,
      signs = {
        text = {
          [vim.diagnostic.severity.ERROR] = " ",
          [vim.diagnostic.severity.WARN] = " ",
          [vim.diagnostic.severity.HINT] = "󰠠 ",
          [vim.diagnostic.severity.INFO] = " ",
        },
      },
      -- the built-in [d and ]d open the float on the diagnostic they land on
      jump = {
        on_jump = function(diagnostic, bufnr)
          if diagnostic then
            vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
          end
        end,
      },
    })

    -- one position encoding for every server, since tsc would pick UTF-8 and the rest UTF-16
    local capabilities = vim.tbl_deep_extend("force", require("cmp_nvim_lsp").default_capabilities(), {
      general = { positionEncodings = { "utf-16" } },
    })
    vim.lsp.config("*", { capabilities = capabilities })

    -- A project gets exactly one TS server, picked by its installed TypeScript:
    -- 7+ ships a native language server (tsc --lsp), older versions use ts_ls.
    local function ts_root(bufnr)
      return vim.fs.root(bufnr, { "bun.lock", "bun.lockb", "package-lock.json", "yarn.lock", "pnpm-lock.yaml" })
    end

    local function ts_major(root)
      local ok, lines = pcall(vim.fn.readfile, root .. "/node_modules/typescript/package.json")
      if not ok then
        return 0
      end
      return tonumber(vim.json.decode(table.concat(lines, "\n")).version:match("^(%d+)")) or 0
    end

    vim.lsp.config("tsc", {
      cmd = function(dispatchers, config)
        local bin = config.root_dir .. "/node_modules/.bin/tsc"
        return vim.lsp.rpc.start({ bin, "--lsp", "--stdio" }, dispatchers, { cwd = config.root_dir })
      end,
      root_dir = function(bufnr, on_dir)
        local root = ts_root(bufnr)
        if root and ts_major(root) >= 7 then
          on_dir(root)
        end
      end,
    })

    vim.lsp.config("ts_ls", {
      root_dir = function(bufnr, on_dir)
        local root = ts_root(bufnr)
        if root and ts_major(root) < 7 then
          on_dir(root)
        end
      end,
      settings = {
        implicitProjectConfiguration = {
          -- type-check js/ts files outside a jsconfig.json/tsconfig.json project
          checkJs = true,
        },
      },
    })

    -- upstream turns typeAware on only when it finds .oxlintrc.json; MondayMadeMeals uses oxlint.config.ts
    vim.lsp.config("oxlint", { settings = { typeAware = true } })

    vim.lsp.config("intelephense", { filetypes = { "php" } })
    vim.lsp.config("gopls", { filetypes = { "go", "gomod" } })

    vim.lsp.config("tailwindcss", {
      settings = {
        tailwindCSS = {
          -- also complete class names inside these helper calls, not just class/className attributes
          classFunctions = { "clsx", "cn", "cva", "twMerge", "tw" },
        },
      },
    })

    vim.lsp.config("lua_ls", {
      settings = {
        Lua = {
          diagnostics = { globals = { "vim" } },
          workspace = {
            library = {
              [vim.fn.expand("$VIMRUNTIME/lua")] = true,
              [vim.fn.stdpath("config") .. "/lua"] = true,
            },
          },
        },
      },
    })

    vim.lsp.enable({ "html", "tsc", "ts_ls", "oxlint", "intelephense", "gopls", "tailwindcss", "lua_ls" })
  end,
}
