local lsps = {
    "lua_ls",
    "ts_ls",
    "eslint",
    "gopls",
    "clangd",
    "ruff",
    "sqls",
}

-- format the file based on lsp
local function cleanFormat()
    vim.lsp.buf.format({})
end

-- Handle jumping between diagnostic issues
local function forwards()
    vim.diagnostic.jump({
        float = true,
        count = 1,
        wrap = true,
    })
end

local function backwards()
    vim.diagnostic.jump({
        float = true,
        count = -1,
        wrap = true,
    })
end

return {
    "neovim/nvim-lspconfig",
    dependencies = {
        "williamboman/mason.nvim", -- LSP installer
        "williamboman/mason-lspconfig.nvim", -- Bridge between Mason & LSP
        "j-hui/fidget.nvim", -- LSP progress indicator
        "folke/neodev.nvim", -- Better Lua dev for Neovim
    },
    config = function()
        -- Mason setup
        require("mason").setup()
        require("mason-lspconfig").setup({
            ensure_installed = lsps,
            automatic_installation = true,
        })

        -- Nvim Lsp
        require("neodev").setup()

        -- Load LSP Configs
        local lspconfig = require("lspconfig")

        -- Common on_attach function for keybindings
        local on_attach = function(client, bufnr)
            local opts = { buffer = bufnr, noremap = true, silent = true }
            vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
            vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
            vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
            vim.keymap.set("n", "<leader>cf", cleanFormat, opts)

            -- jump between issues
            -- vim.keymap.set("n", "<leader>ii", vim.diagnostic.get, opts)
            vim.keymap.set("n", "<leader>ih", backwards, opts)
            vim.keymap.set("n", "<leader>in", forwards, opts)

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
        end

        -- TODO: Find a way to cleanly individually set LSP configs

        -- Setup servers
        for _, lsp in ipairs(lsps) do
            lspconfig[lsp].setup({ on_attach = on_attach })
        end

        -- LSP Progress UI
        require("fidget").setup({})
    end,
}
