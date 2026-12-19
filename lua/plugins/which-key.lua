-- which-key: pops up available keys after <leader> (and after g, z, <C-w>, ...).
-- Alt/Ctrl combos don't need a popup; find them with <leader>? (all keymaps, searchable).
return {
    {
        "folke/which-key.nvim",
        event = "VeryLazy",
        opts = { delay = 300 },
        config = function(_, opts)
            local wk = require("which-key")
            wk.setup(opts)
            -- Group names shown in the popup. Add a line when you create a new <leader>x family.
            wk.add({
                { "<leader>S", group = "sessions" },
                { "<leader>b", group = "buffer / tabs" },
                { "<leader>c", group = "code (format/run)" },
                { "<leader>e", group = "edit helpers" },
                { "<leader>f", group = "find (files/text)" },
                { "<leader>g", group = "git" },
                { "<leader>l", group = "lsp" },
                { "<leader>p", group = "plugins / tools" },
                { "<leader>q", group = "quickfix" },
                { "<leader>t", group = "terminal" },
                { "<leader>u", group = "ui toggles" },
                { "<leader>w", group = "windows" },
                { "<leader>z", group = "folds" },
            })
        end,
    },
}
