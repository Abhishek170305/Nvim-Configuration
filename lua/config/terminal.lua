-- Terminals + compile/run current file. Terminals open at the project root (git etc.).
--   <A-t> / <leader>tt  show/hide the bottom terminal      <A-\> / <leader>tf  floating terminal
--   <leader>th below, <leader>tv right, <leader>td in file's folder, <leader>tp pick one, <leader>tx close
local map = vim.keymap.set
local util = require("config.util")
local root = util.root

local group = vim.api.nvim_create_augroup("UserTerminal", { clear = true })
local last_term -- most recently used terminal buffer

vim.api.nvim_create_autocmd({ "TermOpen", "BufEnter" }, {
    group = group, pattern = "term://*",
    callback = function(ev) last_term = ev.buf end,
})

local function is_term(buf) return vim.api.nvim_buf_is_valid(buf) and vim.bo[buf].buftype == "terminal" end

-- Open a split ("h" = below, "v" = right), then run `cmd` (or a shell) inside it.
local function open_term(layout, cmd, cwd)
    local dir = cwd or root()
    vim.cmd(layout == "v" and "rightbelow 60vsplit" or "belowright 15split")
    vim.cmd("lcd " .. vim.fn.fnameescape(dir))
    if cmd then vim.cmd.terminal(cmd) else vim.cmd.terminal() end
    vim.cmd("startinsert")
end

-- Show an existing terminal buffer (focus its window, or open it in a bottom split).
local function show_term(buf)
    for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        if vim.api.nvim_win_get_buf(w) == buf then
            vim.api.nvim_set_current_win(w)
            vim.cmd("startinsert")
            return
        end
    end
    vim.cmd("belowright 15split")
    vim.api.nvim_win_set_buf(0, buf)
    vim.cmd("startinsert")
end

local function toggle_bottom()
    local open = {}
    for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        local cfg = vim.api.nvim_win_get_config(w)
        if cfg.relative == "" and is_term(vim.api.nvim_win_get_buf(w)) then table.insert(open, w) end
    end
    if #open > 0 then
        for _, w in ipairs(open) do pcall(vim.api.nvim_win_close, w, false) end
    elseif last_term and is_term(last_term) then
        show_term(last_term)
    else
        open_term("h")
    end
end

-- ===== Floating terminal =====
local function start_job(buf, cmd, cwd)
    vim.api.nvim_buf_call(buf, function()
        local o = { cwd = cwd }
        if vim.fn.has("nvim-0.11") == 1 then o.term = true; vim.fn.jobstart(cmd, o) else vim.fn.termopen(cmd, o) end
    end)
end

local function open_float(buf)
    local w, h = math.floor(vim.o.columns * 0.9), math.floor(vim.o.lines * 0.85)
    local win = vim.api.nvim_open_win(buf, true, {
        relative = "editor", width = w, height = h, style = "minimal", border = "rounded",
        row = math.floor((vim.o.lines - h) / 2) - 1, col = math.floor((vim.o.columns - w) / 2),
    })
    vim.cmd("startinsert")
    return win
end

local float = {}
local function toggle_float()
    if float.win and vim.api.nvim_win_is_valid(float.win) then
        vim.api.nvim_win_close(float.win, true)
        float.win = nil
        return
    end
    if not (float.buf and vim.api.nvim_buf_is_valid(float.buf)) then
        local cwd = root()
        float.buf = vim.api.nvim_create_buf(false, true)
        start_job(float.buf, vim.o.shell, cwd)
        vim.api.nvim_create_autocmd("TermClose", {
            buffer = float.buf, once = true,
            callback = function()
                local b = float.buf
                float.buf, float.win = nil, nil
                vim.schedule(function() pcall(vim.api.nvim_buf_delete, b, { force = true }) end)
            end,
        })
    end
    float.win = open_float(float.buf)
end

-- One-shot floating program (lazygit...). Closes itself when the program exits.
local function float_cmd(cmd)
    local cwd = root()
    local buf = vim.api.nvim_create_buf(false, true)
    open_float(buf)
    start_job(buf, cmd, cwd)
    vim.api.nvim_create_autocmd("TermClose", {
        buffer = buf, once = true,
        callback = function() vim.schedule(function() pcall(vim.api.nvim_buf_delete, buf, { force = true }) end) end,
    })
end
_G.UserFloatCmd = float_cmd -- used by plugins/git.lua (lazygit)

-- ===== Keymaps =====
map("n", "<leader>th", function() open_term("h") end, { desc = "Terminal below (project root)" })
map("n", "<leader>tv", function() open_term("v") end, { desc = "Terminal right (project root)" })
map("n", "<leader>td", function() open_term("h", nil, vim.fn.expand("%:p:h")) end, { desc = "Terminal in file's folder" })
map({ "n", "t" }, "<A-t>", toggle_bottom, { desc = "Show/hide terminal" })
map("n", "<leader>tt", toggle_bottom, { desc = "Show/hide terminal" })
map({ "n", "t" }, "<A-\\>", toggle_float, { desc = "Floating terminal" })
map("n", "<leader>tf", toggle_float, { desc = "Floating terminal" })

map("n", "<leader>tp", function()
    local items = {}
    for _, b in ipairs(vim.api.nvim_list_bufs()) do
        if is_term(b) then
            local name = vim.api.nvim_buf_get_name(b):gsub("^term://", "")
            table.insert(items, { text = ("%d: %s"):format(b, name), bufnr = b })
        end
    end
    if #items == 0 then return vim.notify("No terminals open", vim.log.levels.INFO) end
    require("mini.pick").start({
        source = {
            items = items, name = "Terminals",
            choose = function(item) vim.schedule(function() show_term(item.bufnr) end) end,
        },
    })
end, { desc = "Pick an existing terminal" })

map("n", "<leader>tx", function()
    local buf = vim.api.nvim_get_current_buf()
    if not is_term(buf) then return vim.notify("Not a terminal buffer", vim.log.levels.WARN) end
    local job = vim.b[buf].terminal_job_id
    if job and vim.fn.jobwait({ job }, 0)[1] == -1 then
        if vim.fn.confirm("A process is still running. Close the terminal anyway?", "&Yes\n&No", 2) ~= 1 then return end
    end
    vim.cmd("bdelete!")
end, { desc = "Close terminal (asks if running)" })

-- Terminal-mode keys. <Esc><Esc> or <C-\><C-\> leave typing mode; Alt-hjkl jump to other windows.
-- (Ctrl-l / Ctrl-w stay untouched so shell clear / delete-word keep working.)
map("t", "<Esc><Esc>", [[<C-\><C-n>]], { desc = "Terminal: back to Normal mode" })
map("t", "<C-\\><C-\\>", [[<C-\><C-n>]], { desc = "Terminal: back to Normal mode" })
map("t", "<A-h>", [[<C-\><C-n><C-w>h]], { desc = "Terminal: focus left window" })
map("t", "<A-j>", [[<C-\><C-n><C-w>j]], { desc = "Terminal: focus lower window" })
map("t", "<A-k>", [[<C-\><C-n><C-w>k]], { desc = "Terminal: focus upper window" })
map("t", "<A-l>", [[<C-\><C-n><C-w>l]], { desc = "Terminal: focus right window" })

-- ===== Compile / run (<leader>c) =====
-- Add a language by adding one line to `runners`.
local runners = {
    cpp = function(f, out) return ("g++ -std=c++20 -O2 -Wall -Wextra -o %s %s && %s"):format(out, f, out) end,
    c = function(f, out) return ("gcc -O2 -Wall -Wextra -o %s %s && %s"):format(out, f, out) end,
    python = function(f) return "python3 " .. f end,
    go = function(f) return "go run " .. f end,
    lua = function(f) return "lua " .. f end,
    sh = function(f) return "bash " .. f end,
    java = function(f) return "java " .. f end, -- single-file launch (JDK 11+)
    javascript = function(f) return "node " .. f end,
    typescript = function(f) return "npx --yes tsx " .. f end,
    rust = function(f, out)
        if vim.uv.fs_stat(root() .. "/Cargo.toml") then return "cargo run" end
        return ("rustc -o %s %s && %s"):format(out, f, out)
    end,
}

local last_cmd
local function run_in_term(cmd)
    last_cmd = cmd
    open_term("h", cmd)
end

map("n", "<leader>cr", function()
    local run = runners[vim.bo.filetype]
    if not run then
        return vim.notify("No runner for filetype: " .. vim.bo.filetype, vim.log.levels.WARN)
    end
    vim.cmd("silent write")
    local file = vim.fn.shellescape(vim.fn.expand("%:p"))
    local out = vim.fn.shellescape(vim.fn.expand("%:p:r"))
    run_in_term(run(file, out))
end, { desc = "Compile & run current file" })

map("n", "<leader>cm", function() run_in_term("make") end, { desc = "Run make (project root)" })
map("n", "<leader>cc", function()
    if not last_cmd then return vim.notify("Nothing to repeat yet", vim.log.levels.INFO) end
    vim.cmd("silent! wall")
    open_term("h", last_cmd)
end, { desc = "Repeat last compile/run" })
