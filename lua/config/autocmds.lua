-- Small automatic behaviours.
local M = {}
local group = vim.api.nvim_create_augroup("UserAutocmds", { clear = true })
local au = vim.api.nvim_create_autocmd

-- Flash the yanked text so you see what was copied.
au("TextYankPost", { group = group, desc = "Highlight yanked text", callback = function() vim.hl.on_yank() end })

-- Reopen a file at the line where you left it.
au("BufReadPost", {
    group = group, desc = "Restore last cursor position",
    callback = function(ev)
        local mark = vim.api.nvim_buf_get_mark(ev.buf, '"')
        if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(ev.buf) then
            pcall(vim.api.nvim_win_set_cursor, 0, mark)
        end
    end,
})

-- Terminal windows: no numbers; entering one starts typing right away.
au("TermOpen", {
    group = group, desc = "Tidy terminal buffers",
    callback = function()
        vim.wo.number = false
        vim.wo.relativenumber = false
        vim.wo.signcolumn = "no"
        vim.wo.cursorline = false
    end,
})
au("BufEnter", { group = group, pattern = "term://*", desc = "Auto insert mode in terminals", command = "startinsert" })

-- Reload files changed outside Neovim (git checkout, formatters...).
au({ "FocusGained", "TermClose", "TermLeave" }, { group = group, command = "silent! checktime" })

-- Keep splits equal when the terminal window is resized.
au("VimResized", { group = group, command = "tabdo wincmd =" })

-- Create missing folders when saving to a new path.
au("BufWritePre", {
    group = group, desc = "mkdir -p on save",
    callback = function(ev)
        if ev.match:match("^%w%w+:[\\/][\\/]") then return end
        vim.fn.mkdir(vim.fn.fnamemodify(vim.uv.fs_realpath(ev.match) or ev.match, ":p:h"), "p")
    end,
})

-- Press q to close helper windows.
au("FileType", {
    group = group,
    pattern = { "help", "qf", "man", "checkhealth", "lspinfo", "notify", "fugitiveblame" },
    callback = function(ev)
        vim.bo[ev.buf].buflisted = false
        vim.keymap.set("n", "q", "<cmd>close<CR>", { buffer = ev.buf, silent = true, desc = "Close window" })
    end,
})

-- Writing files: wrap lines and spell-check.
au("FileType", {
    group = group, pattern = { "markdown", "text", "gitcommit" },
    callback = function() vim.wo.wrap = true; vim.wo.linebreak = true; vim.wo.spell = true end,
})

-- Per-language indent. (A .editorconfig in the project overrides these automatically.)
au("FileType", {
    group = group,
    pattern = { "javascript", "typescript", "javascriptreact", "typescriptreact", "json", "jsonc", "html", "css", "scss", "yaml", "lua" },
    callback = function() vim.bo.shiftwidth = 2; vim.bo.tabstop = 2; vim.bo.softtabstop = 2 end,
})
au("FileType", {
    group = group, pattern = { "go", "make" },
    callback = function() vim.bo.expandtab = false; vim.bo.shiftwidth = 4; vim.bo.tabstop = 4 end,
})

-- Quickfix: remove the item under the cursor (dd or <leader>qr).
function M.qf_remove()
    if vim.bo.buftype ~= "quickfix" then return end
    local idx = vim.fn.line(".")
    local is_loc = vim.fn.getwininfo(vim.api.nvim_get_current_win())[1].loclist == 1
    local items = is_loc and vim.fn.getloclist(0) or vim.fn.getqflist()
    table.remove(items, idx)
    if is_loc then vim.fn.setloclist(0, items, "r") else vim.fn.setqflist(items, "r") end
    if #items > 0 then pcall(vim.api.nvim_win_set_cursor, 0, { math.min(idx, #items), 0 }) end
end
au("FileType", {
    group = group, pattern = "qf",
    callback = function(ev)
        vim.keymap.set("n", "dd", M.qf_remove, { buffer = ev.buf, desc = "Remove quickfix item" })
    end,
})

return M
