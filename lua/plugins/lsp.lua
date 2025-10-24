-- Format the file based on LSP --
local function clean_format()
  vim.lsp.buf.format({})
  vim.lsp.buf.code_action({
    apply = true,
    context = {
      only = {
        "source.fixAll",
      },
      diagnostics = {},
    }
  })
end

local function on_attach(client, bufnr)
  local opts = { buffer = bufnr, noremap = true, silent = true }
  -- Jump to definition
  vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
  -- Basic Details
  vim.keymap.set("n", "K", function()
    vim.lsp.buf.hover({ border = 'rounded' })
  end, opts)
  -- Signatures when in insert mode
  vim.keymap.set("i", "<C-k>", vim.lsp.buf.signature_help, opts)

  -- Rename token throughout project
  vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
  vim.keymap.set("n", "<leader>cf", clean_format, opts)

  vim.keymap.set("n", "<leader>fr", function()
    vim.lsp.buf.references(nil, {
      on_list = function(res)
        vim.fn.setqflist({}, ' ', { title = 'LSP References', items = res.items })
        vim.cmd('copen')
      end,
    })
  end, opts)

  -- Jump between issues
  vim.keymap.set("n", "<leader>ih", function()
    vim.diagnostic.jump({ float = true, count = -1, wrap = true, border = 'rounded' })
  end, opts)

  vim.keymap.set("n", "<leader>in", function()
    vim.diagnostic.jump({ float = true, count = 1, wrap = true, border = 'rounded' })
  end, opts)

  -- Semantic tokens the correct way (0.11+)
  if client.server_capabilities.semanticTokensProvider then
    local augroup = vim.api.nvim_create_augroup("SemanticTokens", {})
    vim.api.nvim_create_autocmd({ "BufEnter", "BufWritePost", "TextChanged" }, {
      group = augroup,
      buffer = bufnr,
      callback = function()
        vim.lsp.semantic_tokens.start(bufnr, client.id)
      end,
    })
    vim.lsp.semantic_tokens.start(bufnr, client.id)
  end

  -- Autohighlight under cursor when stopped
  if client.server_capabilities.documentHighlightProvider then
    vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
      buffer = bufnr,
      callback = vim.lsp.buf.document_highlight,
    })
    vim.api.nvim_create_autocmd("CursorMoved", {
      buffer = bufnr,
      callback = vim.lsp.buf.clear_references,
    })
  end
end


return {
  {
    "williamboman/mason.nvim",
    config = function()
      require("mason").setup()
    end,
  },
  {
    "williamboman/mason-lspconfig.nvim",
    config = function()
      require("mason-lspconfig").setup({
        ensure_installed = {
          "angularls",
          "lua_ls",
          "ts_ls",
          "eslint",
          "gopls",
          "clangd",
          "sqls",
          "cssls",
        },
      })
    end,
  },
  {
    "neovim/nvim-lspconfig",
    dependencies = { "folke/neodev.nvim" },
    config = function()
      local lspconfig = require("lspconfig")
      local util = require("lspconfig.util")

      require("neodev").setup()

      -- Helper: avoid starting tsserver in Angular workspaces
      local function ts_root_dir(fname)
        if util.root_pattern("angular.json", "nx.json")(fname) ~= nil then
          return nil -- block tsserver here; angularls will run
        end
        return util.root_pattern("package.json", "tsconfig.json", ".git")(fname)
      end

      -- angularls
      lspconfig.angularls.setup({
        on_attach = on_attach,
        -- ngserver auto-detects, but you can pass angularCoreVersion if needed
        -- cmd = { "ngserver", "--stdio", "--angularCoreVersion", "19.2.6" },
        root_dir = util.root_pattern("angular.json", "nx.json"),
        filetypes = { "typescript", "html", "typescriptreact", "typescript.tsx", "htmlangular" },
      })

      -- lua
      lspconfig.lua_ls.setup({
        on_attach = on_attach,
        settings = {
          Lua = {
            runtime = { version = "LuaJIT" },
            diagnostics = { globals = { "vim" } },
            workspace = { checkThirdParty = false },
            telemetry = { enable = false },
          },
        },
      })

      -- tsserver: only outside Angular workspaces
      lspconfig.ts_ls.setup({
        on_attach = on_attach,
        root_dir = ts_root_dir,
        init_options = { hostInfo = "neovim" },
        -- If you prefer tsserver for JS only, uncomment:
        -- filetypes = { "javascript", "javascriptreact", "javascript.jsx" },
      })

      -- eslint: keep this ONE config; set flat config to your reality
      lspconfig.eslint.setup({
        on_attach = on_attach,
        settings = {
          experimental = { useFlatConfig = true }, -- set false if you’re on .eslintrc.*
          format = false,                           -- let Prettier handle formatting
          run = "onType",
          workingDirectory = { mode = "auto" },
        },
        filetypes = {
          "javascript","javascriptreact","javascript.jsx",
          "typescript","typescriptreact","typescript.tsx",
          "vue","svelte","astro",
        },
      })

      lspconfig.cssls.setup({
        on_attach = on_attach,
        cmd = { vim.fn.stdpath('data') .. '/mason/bin/vscode-css-language-server', '--stdio' },
        settings = {
          css = { validate = true },
          scss = { validate = true },
          less = { validate = true },
        },
      })

      lspconfig.gopls.setup({ on_attach = on_attach })
      lspconfig.clangd.setup({ on_attach = on_attach })
      lspconfig.sqls.setup({ on_attach = on_attach })
    end,
  },
}

-- return {
--   {
--     "williamboman/mason.nvim",
--     config = function()
--       require("mason").setup()
--     end
--   },
--   {
--     "williamboman/mason-lspconfig.nvim",
--     config = function()
--       require("mason-lspconfig").setup({
--         automatic_installation = true,
--         ensure_installed = {
--           "lua_ls",
--           "ts_ls",
--           "eslint",
--           "gopls",
--           "clangd",
--           "sqls",
--           "cssls",
--         },
--       })
--     end
--   },
--   {
--     "neovim/nvim-lspconfig",
--     dependencies = {
--       "folke/neodev.nvim"
--     },
--     config = function()
--       local lspconfig = require("lspconfig")
--
--       require("neodev").setup()
--       require("neodev.config").types()
--       lspconfig.lua_ls.setup({
--         on_attach = on_attach,
--         settings = {
--           Lua = {
--             runtime = { version = "LuaJIT" },
--             diagnostics = { globals = { "vim" } },
--             workspace = { checkThirdParty = false },
--             telemetry = { enable = false },
--           },
--         }
--       })
--
--       lspconfig.ts_ls.setup({ on_attach = on_attach })
--
--       lspconfig.eslint.setup({ on_attach = on_attach })
--
--       lspconfig.gopls.setup({ on_attach = on_attach })
--
--       lspconfig.clangd.setup({ on_attach = on_attach })
--
--       lspconfig.sqls.setup({ on_attach = on_attach })
--
--       lspconfig.cssls.setup({ on_attach = on_attach })
--     end -- config
--   }
-- }
