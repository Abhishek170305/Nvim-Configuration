-- Core keymaps that need no plugin. Plugin keymaps live next to their plugin in lua/plugins/.
-- Forgot a key?  <leader>?  = search EVERY keymap      <leader>H = cheat sheet
local map = vim.keymap.set
local function notify(msg) vim.notify(msg, vim.log.levels.INFO) end

-- ===== Save / quit =====
map({ "n", "i" }, "<C-s>", "<cmd>w<CR><Esc>", { desc = "Save file" })
map("n", "<leader>W", "<cmd>w<CR>", { desc = "Save file" })
map("n", "<leader>Q", "<cmd>confirm qa<CR>", { desc = "Quit all" })

-- ===== Editing =====
map("x", "p", [["_dP]], { desc = "Paste over selection without losing clipboard" })
map({ "n", "v" }, "<leader>d", [["_d]], { desc = "Delete without yanking" })
map("i", "<C-c>", "<Esc>", { desc = "Leave insert mode" })
map("n", "<C-c>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlight" })
map("n", "J", "mzJ`z", { desc = "Join lines, keep cursor" })
map("v", "<", "<gv", { desc = "Unindent, keep selection" })
map("v", ">", ">gv", { desc = "Indent, keep selection" })
map("v", "J", ":m '>+1<CR>gv=gv", { desc = "Move selection down" })
map("v", "K", ":m '<-2<CR>gv=gv", { desc = "Move selection up" })
map("n", "<A-j>", "<cmd>m .+1<CR>==", { desc = "Move line down" })
map("n", "<A-k>", "<cmd>m .-2<CR>==", { desc = "Move line up" })
map("n", "<leader>s", [[:%s/\<<C-r><C-w>\>/<C-r><C-w>/gI<Left><Left><Left>]], { desc = "Replace word under cursor (whole file)" })
map("n", "<leader>X", "<cmd>!chmod +x %<CR>", { silent = true, desc = "Make file executable" })

-- ===== Edit helpers (<leader>e) =====
map("n", "<leader>ei", "mzgg=G`z", { desc = "Reindent whole file" })
map("n", "<leader>e=", "mz=ip`z", { desc = "Reindent paragraph" })
map("n", "<leader>ew", [[<cmd>keeppatterns %s/\s\+$//e<CR>]], { desc = "Trim trailing whitespace" })
map("n", "<leader>ef", function() vim.fn.setreg("+", vim.fn.expand("%:t")); notify("Copied file name") end, { desc = "Copy file name" })
map("n", "<leader>ey", function() vim.fn.setreg("+", vim.fn.expand("%:.")); notify("Copied relative path") end, { desc = "Copy relative file path" })
map("n", "<leader>eY", function() vim.fn.setreg("+", vim.fn.expand("%:p")); notify("Copied absolute path") end, { desc = "Copy absolute file path" })
map("n", "<leader>ea", "<cmd>%y+<CR>", { desc = "Copy whole file to clipboard" })

-- ===== Movement (cursor stays centered) =====
map("n", "<C-d>", "<C-d>zz", { desc = "Half page down (centered)" })
map("n", "<C-u>", "<C-u>zz", { desc = "Half page up (centered)" })
map("n", "n", "nzzzv", { desc = "Next search result (centered)" })
map("n", "N", "Nzzzv", { desc = "Previous search result (centered)" })

-- ===== Windows: neighbours with Ctrl-hjkl, ANY window in one step with <A-w> =====
local winpick = require("config.winpick")
map("n", "<C-h>", "<C-w>h", { desc = "Focus left window" })
map("n", "<C-j>", "<C-w>j", { desc = "Focus lower window" })
map("n", "<C-k>", "<C-w>k", { desc = "Focus upper window" })
map("n", "<C-l>", "<C-w>l", { desc = "Focus right window" })
map("n", "<C-Up>", "<cmd>resize +2<CR>", { desc = "Taller window" })
map("n", "<C-Down>", "<cmd>resize -2<CR>", { desc = "Shorter window" })
map("n", "<C-Left>", "<cmd>vertical resize -2<CR>", { desc = "Narrower window" })
map("n", "<C-Right>", "<cmd>vertical resize +2<CR>", { desc = "Wider window" })
map("n", "<A-w>", winpick.jump, { desc = "Jump to any window (pick letter)" })
map("t", "<A-w>", [[<C-\><C-n><A-w>]], { remap = true, desc = "Terminal: jump to any window" })
map("n", "<leader>ww", winpick.jump, { desc = "Jump to any window (pick letter)" })
map("n", "<leader>wx", winpick.swap, { desc = "Swap buffer with picked window" })
map("n", "<leader>wv", "<cmd>vsplit<CR>", { desc = "Split vertical" })
map("n", "<leader>ws", "<cmd>split<CR>", { desc = "Split horizontal" })
map("n", "<leader>wc", "<cmd>close<CR>", { desc = "Close window" })
map("n", "<leader>wo", "<cmd>only<CR>", { desc = "Close all other windows" })
map("n", "<leader>w=", "<C-w>=", { desc = "Equalize window sizes" })
map("n", "<leader>wp", "<C-w>p", { desc = "Previous window" })
map("n", "<leader>wr", "<C-w>r", { desc = "Rotate windows" })
map("n", "<leader>wm", function() require("mini.misc").zoom() end, { desc = "Maximize / restore window" })
map("n", "<leader>wH", "<C-w>H", { desc = "Move window far left" })
map("n", "<leader>wJ", "<C-w>J", { desc = "Move window to bottom" })
map("n", "<leader>wK", "<C-w>K", { desc = "Move window to top" })
map("n", "<leader>wL", "<C-w>L", { desc = "Move window far right" })

-- ===== Buffers / tabs. Alt-1..0, Alt-h/l and friends live in plugins/bufferline.lua =====
map("n", "<A-h>", "<cmd>bprevious<CR>", { desc = "Previous buffer" })
map("n", "<A-l>", "<cmd>bnext<CR>", { desc = "Next buffer" })
local function close_buffer() require("mini.bufremove").delete(0, false) end -- keeps window layout
map("n", "<A-q>", close_buffer, { desc = "Close buffer (keep window)" })
map("n", "<leader>bd", close_buffer, { desc = "Close buffer (keep window)" })
map("n", "<leader>bb", "<cmd>b#<CR>", { desc = "Switch to last buffer" })
map("n", "<leader>bn", "<cmd>enew<CR>", { desc = "New empty buffer" })

-- ===== Quickfix (<leader>q); [q ]q jump between items (built in) =====
local function qf_open() return vim.fn.getqflist({ winid = 0 }).winid ~= 0 end
map("n", "<leader>qo", "<cmd>copen<CR>", { desc = "Open quickfix" })
map("n", "<leader>qc", "<cmd>cclose<CR>", { desc = "Close quickfix" })
map("n", "<leader>qt", function() vim.cmd(qf_open() and "cclose" or "copen") end, { desc = "Toggle quickfix list" })
map("n", "<leader>qx", function() vim.fn.setqflist({}, "r"); vim.cmd("cclose") end, { desc = "Clear quickfix" })
map("n", "<leader>ql", function()
    local open = vim.fn.getloclist(0, { winid = 0 }).winid ~= 0
    local ok = pcall(vim.cmd, open and "lclose" or "lopen")
    if not ok then notify("Location list is empty") end
end, { desc = "Toggle location list" })
map("n", "<leader>qr", function() require("config.autocmds").qf_remove() end, { desc = "Remove item (in quickfix; or press dd)" })
map("n", "<leader>qd", function() vim.diagnostic.setqflist({ open = true }) end, { desc = "Diagnostics to quickfix" })

-- ===== Diagnostics: ]d [d (any), ]e [e (errors), ]w [w (warnings) =====
local sev = vim.diagnostic.severity
local function jump(count, severity)
    return function() vim.diagnostic.jump({ count = count, severity = severity, float = true }) end
end
map("n", "]e", jump(1, sev.ERROR), { desc = "Next error" })
map("n", "[e", jump(-1, sev.ERROR), { desc = "Previous error" })
map("n", "]w", jump(1, sev.WARN), { desc = "Next warning" })
map("n", "[w", jump(-1, sev.WARN), { desc = "Previous warning" })

-- ===== Folds (<leader>z) =====
map("n", "<leader>zo", "zR", { desc = "Open all folds" })
map("n", "<leader>zc", "zM", { desc = "Close all folds" })
map("n", "<leader>za", "za", { desc = "Toggle fold under cursor" })
map("n", "<leader>zf", "zMzvzz", { desc = "Focus: fold all, open current" })

-- ===== UI toggles (<leader>u) =====
local function toggle_opt(opt, label)
    return function()
        vim.wo[opt] = not vim.wo[opt]
        notify(label .. (vim.wo[opt] and " ON" or " OFF"))
    end
end
map("n", "<leader>uf", function()
    vim.g.format_on_save = not vim.g.format_on_save
    notify("Format on save " .. (vim.g.format_on_save and "ON" or "OFF"))
end, { desc = "Toggle format on save" })
map("n", "<leader>uw", toggle_opt("wrap", "Wrap"), { desc = "Toggle line wrap" })
map("n", "<leader>un", toggle_opt("relativenumber", "Relative numbers"), { desc = "Toggle relative numbers" })
map("n", "<leader>us", toggle_opt("spell", "Spell check"), { desc = "Toggle spell check" })
map("n", "<leader>ud", function()
    vim.diagnostic.enable(not vim.diagnostic.is_enabled())
    notify("Diagnostics " .. (vim.diagnostic.is_enabled() and "ON" or "OFF"))
end, { desc = "Toggle diagnostics" })
map("n", "<leader>uh", function()
    vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled())
end, { desc = "Toggle inlay hints" })
map("n", "<leader>uu", function()
    vim.cmd.packadd("nvim.undotree")
    require("undotree").open()
end, { desc = "Undo tree" })

-- ===== Plugins / tools (<leader>p) =====
map("n", "<leader>pl", "<cmd>Lazy<CR>", { desc = "Plugin manager (Lazy)" })
map("n", "<leader>pu", "<cmd>Lazy update<CR>", { desc = "Update plugins" })
map("n", "<leader>ps", "<cmd>Lazy sync<CR>", { desc = "Sync plugins (install/clean/update)" })
map("n", "<leader>pc", "<cmd>Lazy clean<CR>", { desc = "Remove unused plugins" })
map("n", "<leader>pp", "<cmd>Lazy profile<CR>", { desc = "Startup profile" })
map("n", "<leader>pm", "<cmd>Mason<CR>", { desc = "Mason (LSP/formatter installer)" })
map("n", "<leader>pi", "<cmd>ToolsInstall<CR>", { desc = "Install all language tools" })
map("n", "<leader>pe", function() require("mini.files").open(vim.fn.stdpath("config")) end, { desc = "Edit Neovim config" })

-- ===== Misc =====
map("n", "<leader>re", "<cmd>restart<CR>", { desc = "Restart Neovim (keeps config)" })
map("n", "<leader>H", function() require("config.cheatsheet").open() end, { desc = "Cheat sheet" })
map("n", "<F1>", function() require("config.cheatsheet").open() end, { desc = "Cheat sheet" })
