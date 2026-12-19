-- Git: line markers (mini.diff, set up in mini.lua) + full client (fugitive) + lazygit if installed.
-- mini.diff built-ins: ghgh stage hunk, gHgH reset hunk, [h ]h next/prev hunk, gh/gH + motion for ranges.
local function diff() return require("mini.diff") end
local function extra() return require("mini.extra") end

return {
    {
        "tpope/vim-fugitive",
        cmd = { "Git", "G", "Gdiffsplit", "Gvdiffsplit", "Gread", "Gwrite", "GBrowse" },
        keys = {
            { "<leader>gg", "<cmd>tabnew | Git | only<CR>", desc = "Git status (fugitive, new tab)" },
            { "<leader>gG", function()
                if vim.fn.executable("lazygit") == 1 then _G.UserFloatCmd("lazygit")
                else vim.notify("lazygit is not installed (pacman -S lazygit)", vim.log.levels.WARN) end
            end, desc = "Lazygit (floating)" },
            { "<leader>gd", "<cmd>Gvdiffsplit<CR>", desc = "Diff file vs index" },
            { "<leader>gf", "<cmd>Git blame<CR>", desc = "Blame whole file" },
            { "<leader>gB", function()
                local line, file = vim.fn.line("."), vim.fn.expand("%:p")
                if vim.bo.buftype ~= "" or file == "" then return vim.notify("Not a file buffer", vim.log.levels.WARN) end
                local out = vim.system({ "git", "blame", "-L", line .. "," .. line, "--", file },
                    { cwd = vim.fn.expand("%:p:h"), text = true }):wait()
                vim.notify(vim.trim(out.stdout ~= "" and out.stdout or out.stderr))
            end, desc = "Blame current line" },
            { "<leader>gl", "<cmd>Git log --oneline --graph --decorate -n 200<CR>", desc = "Git log (graph)" },
            { "<leader>gP", "<cmd>Git push<CR>", desc = "Git push" },
            { "<leader>gu", "<cmd>Git pull<CR>", desc = "Git pull" },
            -- hunks (mini.diff)
            { "<leader>gp", function() diff().toggle_overlay(0) end, desc = "Preview hunks (overlay)" },
            { "<leader>gs", "ghgh", remap = true, desc = "Stage hunk" },
            { "<leader>gr", "gHgH", remap = true, desc = "Reset hunk" },
            { "<leader>gq", function()
                vim.fn.setqflist(diff().export("qf", { scope = "all" }), "r")
                vim.cmd("copen")
            end, desc = "All hunks to quickfix" },
            -- pickers
            { "<leader>gh", function() extra().pickers.git_hunks() end, desc = "Pick git hunks" },
            { "<leader>gc", function() extra().pickers.git_commits() end, desc = "Pick git commits" },
            { "<leader>gC", function() extra().pickers.git_commits({ path = vim.fn.expand("%:p") }) end, desc = "Commits of this file" },
            { "<leader>gb", function() extra().pickers.git_branches() end, desc = "Pick git branches" },
        },
    },
}
