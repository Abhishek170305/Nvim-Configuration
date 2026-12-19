-- Tab bar. Every open file is a numbered "tab"; Alt-1 ... Alt-9, Alt-0 (= 10th) jump straight to it.
-- Terminals are not shown as tabs (use <A-t> / <leader>tp for those).
local keys = {
    { "<A-h>", "<cmd>BufferLineCyclePrev<CR>", desc = "Previous tab" },
    { "<A-l>", "<cmd>BufferLineCycleNext<CR>", desc = "Next tab" },
    { "<leader>bp", "<cmd>BufferLineTogglePin<CR>", desc = "Pin / unpin tab" },
    { "<leader>bP", "<cmd>BufferLinePick<CR>", desc = "Pick a tab by letter" },
    { "<leader>bD", "<cmd>BufferLinePickClose<CR>", desc = "Pick a tab to close" },
    { "<leader>bo", "<cmd>BufferLineCloseOthers<CR>", desc = "Close all other tabs" },
    { "<leader>bl", "<cmd>BufferLineCloseLeft<CR>", desc = "Close tabs to the left" },
    { "<leader>br", "<cmd>BufferLineCloseRight<CR>", desc = "Close tabs to the right" },
    { "<leader>b<", "<cmd>BufferLineMovePrev<CR>", desc = "Move tab left" },
    { "<leader>b>", "<cmd>BufferLineMoveNext<CR>", desc = "Move tab right" },
}
for i = 1, 10 do
    local key = i % 10 -- the 10th tab lives on 0
    keys[#keys + 1] = { "<A-" .. key .. ">", "<cmd>BufferLineGoToBuffer " .. i .. "<CR>", desc = "Go to tab " .. i }
    keys[#keys + 1] = {
        "<A-" .. key .. ">", [[<C-\><C-n><cmd>BufferLineGoToBuffer ]] .. i .. "<CR>",
        mode = "t", desc = "Go to tab " .. i,
    }
end

return {
    {
        "akinsho/bufferline.nvim",
        version = "*",
        event = "VeryLazy",
        dependencies = { "nvim-mini/mini.nvim" }, -- provides icons
        keys = keys,
        opts = {
            options = {
                numbers = function(o) return tostring(o.ordinal) end,
                close_command = function(n) require("mini.bufremove").delete(n, false) end,
                right_mouse_command = function(n) require("mini.bufremove").delete(n, false) end,
                diagnostics = "nvim_lsp",
                always_show_bufferline = false, -- hidden while only one file is open
                show_buffer_close_icons = false,
                show_close_icon = false,
                show_buffer_icons = vim.g.have_nerd_font,
                separator_style = "thin",
                custom_filter = function(buf) return vim.bo[buf].buftype ~= "terminal" end,
            },
        },
    },
}
