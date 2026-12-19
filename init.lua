-- Entry point. Load order matters: leader -> options -> keymaps -> plugins -> terminal/commands.
-- Everything is documented in README.md (press <leader>H inside Neovim for the cheat sheet).

-- Leader must be set before any mapping is created.
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Set to false if icons show as boxes/question marks (no Nerd Font installed).
vim.g.have_nerd_font = true

-- Neovim nightly's new UI (messages/cmdline). Wrapped so other builds don't crash.
pcall(function() require("vim._core.ui2").enable({}) end)

require("config.options")   -- editor settings
require("config.keymaps")   -- core keymaps (no plugin needed)
require("config.autocmds")  -- small automatic behaviours
require("config.lazy")      -- plugin manager: loads every file in lua/plugins/
require("config.terminal")  -- terminals + compile/run current file
require("config.commands")  -- :Cheatsheet, :ToolsInstall
