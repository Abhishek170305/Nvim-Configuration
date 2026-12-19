-- Completion popup (blink.cmp).
--   * auto_brackets off  -> accepting a function never adds its own "()" on top of mini.pairs
--   * signature help off -> no popup appearing when you type "("
--   * <CR> only accepts when you picked an item; otherwise it falls through to mini.pairs
return {
    {
        "saghen/blink.cmp",
        version = "1.*", -- prebuilt fast binary is downloaded automatically
        event = { "InsertEnter", "CmdlineEnter" },
        dependencies = { "rafamadriz/friendly-snippets" }, -- ready-made snippets for most languages
        opts = {
            -- enter preset: <CR> accept, <C-n>/<C-p> or arrows select, <C-e> close,
            -- <Tab>/<S-Tab> jump inside snippets, <C-Space> open menu, <C-b>/<C-f> scroll docs.
            keymap = { preset = "enter" },
            completion = {
                accept = { auto_brackets = { enabled = false } },
                list = { selection = { preselect = false, auto_insert = false } },
                documentation = { auto_show = true, auto_show_delay_ms = 300 },
            },
            signature = { enabled = false },
            sources = { default = { "lsp", "path", "snippets", "buffer" } },
            fuzzy = { implementation = "prefer_rust_with_warning" }, -- falls back to Lua if binary missing
        },
    },
}
