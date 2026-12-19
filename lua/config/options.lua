-- Editor options only. Nothing here changes the colors of your theme.
local o = vim.opt

vim.g.netrw_banner = 0            -- hide netrw banner (fallback explorer)
vim.g.format_on_save = false      -- true = format on every save (toggle live with <leader>uf)

o.number = true                   -- absolute line number on current line
o.relativenumber = true           -- relative numbers elsewhere (fast jumps like 5j)
o.signcolumn = "yes"              -- always show sign column (no text shifting)
o.colorcolumn = "0"               -- no ruler line
o.cursorline = true               -- highlight the current line
o.scrolloff = 8                   -- keep 8 lines visible above/below cursor
o.guicursor = ""                  -- block cursor in every mode
o.wrap = false                    -- no line wrapping
o.laststatus = 3                  -- one global statusline
o.termguicolors = true
o.mouse = "a"                     -- mouse works (click windows, resize, scroll)
o.confirm = true                  -- ask instead of failing when quitting with unsaved files
o.pumheight = 12                  -- max completion popup height
o.splitkeep = "screen"            -- splitting doesn't make the text jump
o.list = true                     -- show tabs and trailing spaces
o.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
pcall(function() o.winborder = "rounded" end) -- rounded floating windows (Neovim 0.11+)

o.tabstop = 4                     -- a tab looks like 4 spaces
o.softtabstop = 4
o.shiftwidth = 4                  -- indent size
o.expandtab = true                -- insert spaces, not tabs
o.smartindent = true              -- auto indent new lines

o.ignorecase = true               -- case-insensitive search...
o.smartcase = true                -- ...unless you type a capital
o.inccommand = "split"            -- live preview of :s substitutions

o.splitbelow = true               -- new horizontal splits open below
o.splitright = true               -- new vertical splits open right

o.swapfile = false                -- no .swp files
o.backup = false                  -- no backup files
o.undofile = true                 -- keep undo history across sessions
local undo_dir = vim.fn.stdpath("data") .. "/undodir"
vim.fn.mkdir(undo_dir, "p")
o.undodir = undo_dir

o.clipboard:append("unnamedplus") -- share yank/paste with system clipboard
o.isfname:append("@-@")           -- allow @ in file names for gf
o.completeopt = "menu,menuone,noselect" -- completion popup behaviour
o.shortmess:append("c")           -- no "match 1 of 2" messages
o.timeoutlen = 500                -- wait 500ms for key sequences (which-key delay)
o.updatetime = 250                -- faster CursorHold / diagnostics
o.exrc = true                     -- per-project .nvim.lua (Neovim asks once before trusting it)
o.sessionoptions = "buffers,curdir,tabpages,winsize,help,globals,folds"

-- Folding via Treesitter; everything starts opened (set per-buffer in plugins/treesitter.lua).
o.foldlevel = 99
o.foldlevelstart = 99
o.foldtext = ""                   -- keep syntax colors on folded lines
