-- Window picker: shows a big letter on every window, press it to jump there.
-- Any window -> any window in ONE step (top-left to bottom-right, no Ctrl-w chains).
--   <A-w> or <leader>ww  jump      <leader>wx  swap current window's buffer with the picked one
local M = {}

local LABELS = "asdfghjklqwertyuiopzxcvbnm"

vim.api.nvim_set_hl(0, "WinPickLabel", { link = "IncSearch", default = true })

-- Returns the chosen window id (or nil if cancelled). Skips floating windows.
function M.pick()
    local wins = vim.tbl_filter(function(w)
        return vim.api.nvim_win_get_config(w).relative == ""
    end, vim.api.nvim_tabpage_list_wins(0))
    if #wins <= 1 then return wins[1] end

    local floats, by_key = {}, {}
    for i, w in ipairs(wins) do
        local key = LABELS:sub(i, i)
        if key == "" then break end
        by_key[key] = w
        local buf = vim.api.nvim_create_buf(false, true)
        vim.api.nvim_buf_set_lines(buf, 0, -1, false, { "  " .. key:upper() .. "  " })
        local f = vim.api.nvim_open_win(buf, false, {
            relative = "win", win = w, style = "minimal", border = "rounded",
            width = 5, height = 1, focusable = false, zindex = 250,
            row = math.max(0, math.floor(vim.api.nvim_win_get_height(w) / 2) - 1),
            col = math.max(0, math.floor(vim.api.nvim_win_get_width(w) / 2) - 3),
        })
        vim.wo[f].winhighlight = "Normal:WinPickLabel,FloatBorder:WinPickLabel"
        table.insert(floats, f)
    end
    vim.cmd("redraw")
    local ok, ch = pcall(vim.fn.getcharstr)
    for _, f in ipairs(floats) do pcall(vim.api.nvim_win_close, f, true) end
    if not ok then return nil end
    return by_key[ch:lower()]
end

function M.jump()
    local w = M.pick()
    if w and vim.api.nvim_win_is_valid(w) then vim.api.nvim_set_current_win(w) end
end

function M.swap()
    local cur = vim.api.nvim_get_current_win()
    local w = M.pick()
    if not w or w == cur then return end
    local b1, b2 = vim.api.nvim_win_get_buf(cur), vim.api.nvim_win_get_buf(w)
    vim.api.nvim_win_set_buf(cur, b2)
    vim.api.nvim_win_set_buf(w, b1)
    vim.api.nvim_set_current_win(w)
end

return M
