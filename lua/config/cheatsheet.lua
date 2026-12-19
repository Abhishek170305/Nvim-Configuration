-- Floating cheat sheet: shows CHEATSHEET.md from the config folder. q or <Esc> closes it.
local M = {}

function M.open()
    local path = vim.fn.stdpath("config") .. "/CHEATSHEET.md"
    local ok, lines = pcall(vim.fn.readfile, path)
    if not ok then return vim.notify("Missing " .. path, vim.log.levels.ERROR) end
    local buf = vim.api.nvim_create_buf(false, true)
    vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
    vim.bo[buf].filetype = "markdown"
    vim.bo[buf].modifiable = false
    local w, h = math.floor(vim.o.columns * 0.85), math.floor(vim.o.lines * 0.85)
    local win = vim.api.nvim_open_win(buf, true, {
        relative = "editor", width = w, height = h, border = "rounded", title = " Cheat sheet (q to close) ",
        row = math.floor((vim.o.lines - h) / 2) - 1, col = math.floor((vim.o.columns - w) / 2),
    })
    vim.wo[win].wrap = false
    vim.wo[win].spell = false
    for _, k in ipairs({ "q", "<Esc>" }) do
        vim.keymap.set("n", k, "<cmd>close<CR>", { buffer = buf, silent = true })
    end
end

return M
