-- Custom commands.
vim.api.nvim_create_user_command("Cheatsheet", function() require("config.cheatsheet").open() end,
    { desc = "Open the key cheat sheet" })

-- :ToolsInstall -> install every language server + formatter listed in lua/config/tools.lua
vim.api.nvim_create_user_command("ToolsInstall", function()
    local ok, err = pcall(function()
        require("lazy").load({ plugins = { "mason.nvim" } })
        local tools = require("config.tools")
        local wanted = vim.list_extend(vim.tbl_values(tools.servers), tools.formatters)
        local registry = require("mason-registry")
        registry.refresh(function()
            for _, name in ipairs(wanted) do
                local found, pkg = pcall(registry.get_package, name)
                if found and not pkg:is_installed() then
                    vim.notify("Mason: installing " .. name)
                    pkg:install()
                end
            end
            vim.notify("Mason: all tools queued. Watch progress with :Mason", vim.log.levels.INFO)
        end)
    end)
    if not ok then vim.notify("ToolsInstall failed: " .. tostring(err), vim.log.levels.ERROR) end
end, { desc = "Install all LSP servers + formatters from config/tools.lua" })
