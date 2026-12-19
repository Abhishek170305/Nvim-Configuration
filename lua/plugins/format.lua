-- Formatting: external formatter if installed, else the LSP. <leader>cf formats; <leader>uf toggles format-on-save.
return {
    {
        "stevearc/conform.nvim",
        event = "BufWritePre",
        cmd = "ConformInfo",
        keys = {
            {
                "<leader>cf",
                function()
                    local range -- in visual mode format only the selected lines
                    if vim.fn.mode():match("[vV\22]") then
                        local s, e = vim.fn.line("v"), vim.fn.line(".")
                        if s > e then s, e = e, s end
                        range = { start = { s, 0 }, ["end"] = { e, math.huge } }
                    end
                    require("conform").format({ async = true, range = range })
                end,
                mode = { "n", "x" },
                desc = "Format buffer / selection",
            },
        },
        opts = {
            formatters_by_ft = {
                c = { "clang-format" }, cpp = { "clang-format" },
                java = { "google-java-format" },
                python = { "ruff_format" },
                lua = { "stylua" },
                sh = { "shfmt" }, bash = { "shfmt" },
                javascript = { "prettier" }, typescript = { "prettier" },
                javascriptreact = { "prettier" }, typescriptreact = { "prettier" },
                json = { "prettier" }, html = { "prettier" }, css = { "prettier" },
                yaml = { "prettier" }, markdown = { "prettier" },
                sql = { "sqlfluff" },
            },
            default_format_opts = { lsp_format = "fallback" }, -- no formatter listed -> use LSP
            format_on_save = function()
                if not vim.g.format_on_save then return nil end
                return { timeout_ms = 1500, lsp_format = "fallback" }
            end,
        },
    },
}
