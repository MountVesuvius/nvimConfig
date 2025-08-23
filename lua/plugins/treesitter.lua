local languages = {
    "lua",
    "javascript",
    "typescript",
    "python",
    "go",
    "json",
    "bash",
    "html",
    "css",
    "yaml",
    "c",
}

return {
    {
        "nvim-treesitter/nvim-treesitter",
        build = ":TSUpdate", -- Automatically update parsers
        event = { "BufReadPre", "BufNewFile" }, -- Load only when needed
        opts = {
            ensure_installed = languages,
            highlight = {
                enable = true,
                additional_vim_regex_highlighting = false
            },
            indent = { enable = true },
            incremental_selection = {
                enable = true,
                -- keymaps = {
                    -- init_selection = "<CR>",
                    -- node_incremental = "<CR>",
                    -- scope_incremental = "<S-CR>",
                    --node_decremental = "<BS>",
                -- },
            },
        },
        config = function(_, opts)
            require("nvim-treesitter.configs").setup(opts)
        end,
    }
}
