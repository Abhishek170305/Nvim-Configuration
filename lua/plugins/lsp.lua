-- Language servers (code intelligence) + diagnostics. Languages are listed in lua/config/tools.lua.
-- Install them with :ToolsInstall (or :Mason). Installed servers are enabled automatically.
return {
    {
        "mason-org/mason.nvim",
        cmd = { "Mason", "MasonInstall", "MasonUpdate", "MasonUninstall", "MasonLog" },
        opts = { ui = { border = "rounded" } },
    },
    {
        "neovim/nvim-lspconfig",
        event = { "BufReadPre", "BufNewFile" },
        dependencies = { "mason-org/mason.nvim", "saghen/blink.cmp" },
        config = function()
            local map = vim.keymap.set

            -- Give every server blink's completion capabilities.
            vim.lsp.config("*", { capabilities = require("blink.cmp").get_lsp_capabilities() })

            -- Per-server tweaks.
            vim.lsp.config("lua_ls", {
                settings = { Lua = {
                    diagnostics = { globals = { "vim" } },
                    workspace = { checkThirdParty = false },
                    telemetry = { enable = false },
                } },
            })
            vim.lsp.config("clangd", {
                cmd = { "clangd", "--background-index", "--clang-tidy", "--header-insertion=iwyu", "--completion-style=detailed" },
            })

            -- Enable a server only if its executable exists (no errors for missing ones).
            for name in pairs(require("config.tools").servers) do
                local cfg = vim.lsp.config[name]
                local cmd = cfg and cfg.cmd
                if type(cmd) ~= "table" or vim.fn.executable(cmd[1]) == 1 then
                    vim.lsp.enable(name)
                end
            end

            -- ===== Diagnostics look =====
            vim.diagnostic.config({
                virtual_text = { spacing = 2, source = "if_many" },
                severity_sort = true,
                float = { border = "rounded", source = "if_many" },
            })

            -- ===== LSP keymaps (only in buffers with a server attached) =====
            -- Built in already: K hover, grn rename, gra action, grr refs, gri impl, gO symbols, [d ]d diagnostics.
            vim.api.nvim_create_autocmd("LspAttach", {
                group = vim.api.nvim_create_augroup("UserLsp", { clear = true }),
                callback = function(ev)
                    local function lmap(mode, lhs, rhs, desc) map(mode, lhs, rhs, { buffer = ev.buf, desc = desc }) end
                    local extra = require("mini.extra")
                    lmap("n", "gd", vim.lsp.buf.definition, "Go to definition")
                    lmap("n", "gD", vim.lsp.buf.declaration, "Go to declaration")
                    lmap("n", "gy", vim.lsp.buf.type_definition, "Go to type definition")
                    lmap("i", "<C-k>", vim.lsp.buf.signature_help, "Signature help (arguments)")
                    lmap("n", "<leader>lh", vim.lsp.buf.hover, "Hover docs")
                    lmap("n", "<leader>lH", vim.lsp.buf.signature_help, "Signature help")
                    lmap("n", "<leader>ln", vim.lsp.buf.rename, "Rename symbol")
                    lmap({ "n", "x" }, "<leader>la", vim.lsp.buf.code_action, "Code action")
                    lmap("n", "<leader>le", vim.diagnostic.open_float, "Line diagnostics")
                    lmap("n", "<leader>lr", function() extra.pickers.lsp({ scope = "references" }) end, "References")
                    lmap("n", "<leader>ld", function() extra.pickers.lsp({ scope = "definition" }) end, "Definitions")
                    lmap("n", "<leader>lt", function() extra.pickers.lsp({ scope = "type_definition" }) end, "Type definitions")
                    lmap("n", "<leader>li", function() extra.pickers.lsp({ scope = "implementation" }) end, "Implementations")
                    lmap("n", "<leader>ls", function() extra.pickers.lsp({ scope = "document_symbol" }) end, "Symbols in file")
                    lmap("n", "<leader>lS", function() extra.pickers.lsp({ scope = "workspace_symbol" }) end, "Symbols in project")
                    lmap("n", "<leader>lI", "<cmd>checkhealth vim.lsp<CR>", "LSP status / info")
                    lmap("n", "<leader>lR", function() pcall(vim.cmd, "lsp restart") end, "Restart LSP servers")
                end,
            })
        end,
    },
}
