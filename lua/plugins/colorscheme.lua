-- Colorscheme. Swap it here (e.g. "folke/tokyonight.nvim") and change the name below.
return {
    {
        "bluz71/vim-moonfly-colors",
        name = "moonfly",
        lazy = false,
        priority = 1000, -- load before everything else
        config = function() pcall(vim.cmd.colorscheme, "moonfly") end,
    },
}
