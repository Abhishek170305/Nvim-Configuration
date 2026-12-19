-- Plugin manager: lazy.nvim (bootstraps itself on first start).
--   Add a plugin    -> create lua/plugins/<name>.lua that returns a spec (see README).
--   Remove a plugin -> delete its file, restart, run :Lazy clean.
--   Optional bundles (debugger, markdown...) -> list them in lua/config/extras.lua.
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    local out = vim.fn.system({
        "git", "clone", "--filter=blob:none", "--branch=stable",
        "https://github.com/folke/lazy.nvim.git", lazypath,
    })
    if vim.v.shell_error ~= 0 then
        error("Could not clone lazy.nvim (is git installed / are you online?):\n" .. out)
    end
end
vim.opt.rtp:prepend(lazypath)

local spec = { { import = "plugins" } }
for _, name in ipairs(require("config.extras")) do
    table.insert(spec, { import = "extras." .. name })
end

require("lazy").setup({
    spec = spec,
    install = { colorscheme = { "moonfly", "habamax" } },
    checker = { enabled = false },                -- update only when YOU run :Lazy update
    change_detection = { notify = false },
    ui = { border = "rounded" },
    performance = {
        rtp = { disabled_plugins = { "gzip", "tarPlugin", "tohtml", "tutor", "zipPlugin" } },
    },
})
