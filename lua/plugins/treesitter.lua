-- Treesitter (main branch): better highlighting + code folding.
-- Needs the `tree-sitter` CLI and a C compiler on first install (pacman -S tree-sitter-cli gcc).
return {
    {
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        lazy = false, -- this plugin does not support lazy-loading
        build = ":TSUpdate",
        config = function()
            -- Parsers to install (already-installed ones are skipped). Add languages here.
            require("nvim-treesitter").install({
                "c", "cpp", "java", "python", "go", "rust", "lua", "sql", "bash",
                "javascript", "typescript", "tsx", "html", "css", "json", "yaml", "toml",
                "markdown", "markdown_inline", "vim", "vimdoc", "dockerfile", "http", "regex", "diff",
            })

            -- Start highlighting + folding for every filetype that has a parser.
            vim.api.nvim_create_autocmd("FileType", {
                group = vim.api.nvim_create_augroup("UserTreesitter", { clear = true }),
                callback = function(ev)
                    local lang = vim.treesitter.language.get_lang(vim.bo[ev.buf].filetype)
                    if not lang or not pcall(vim.treesitter.language.add, lang) then return end
                    if pcall(vim.treesitter.start, ev.buf, lang) then
                        vim.wo[0][0].foldmethod = "expr"
                        vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
                    end
                end,
            })
        end,
    },
    {
        -- Keeps the current function/class header pinned at the top while you scroll in long code.
        "nvim-treesitter/nvim-treesitter-context",
        main = "treesitter-context",
        event = "VeryLazy",
        opts = { max_lines = 3 },
        keys = {
            { "[x", function() require("treesitter-context").go_to_context(vim.v.count1) end, desc = "Jump to function/class start" },
        },
    },
}
