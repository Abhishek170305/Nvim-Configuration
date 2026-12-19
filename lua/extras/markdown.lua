-- Rendered markdown (headings, tables, code blocks look nice inside Neovim). Enable with "markdown".
return {
    {
        "MeanderingProgrammer/render-markdown.nvim",
        ft = { "markdown" },
        dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-mini/mini.nvim" },
        opts = {},
        keys = { { "<leader>um", "<cmd>RenderMarkdown toggle<CR>", desc = "Toggle markdown rendering" } },
    },
}
