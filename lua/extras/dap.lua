-- Debugger. Enable with "dap" in lua/config/extras.lua.
-- F5 start/continue, F9 breakpoint, F10 step over, F11 step into, Shift-F11 step out.
-- Adapters (python=debugpy, c/c++/rust=codelldb, go=delve) are installed through Mason on first start.
return {
    {
        "mfussenegger/nvim-dap",
        dependencies = {
            { "rcarriga/nvim-dap-ui", dependencies = { "nvim-neotest/nvim-nio" } },
            "theHamsta/nvim-dap-virtual-text",
            { "jay-babu/mason-nvim-dap.nvim", dependencies = { "mason-org/mason.nvim" } },
        },
        keys = {
            { "<F5>", function() require("dap").continue() end, desc = "Debug: start / continue" },
            { "<F9>", function() require("dap").toggle_breakpoint() end, desc = "Debug: toggle breakpoint" },
            { "<F10>", function() require("dap").step_over() end, desc = "Debug: step over" },
            { "<F11>", function() require("dap").step_into() end, desc = "Debug: step into" },
            { "<S-F11>", function() require("dap").step_out() end, desc = "Debug: step out" },
            { "<leader>Db", function() require("dap").toggle_breakpoint() end, desc = "Toggle breakpoint" },
            { "<leader>DB", function() require("dap").set_breakpoint(vim.fn.input("Condition: ")) end, desc = "Conditional breakpoint" },
            { "<leader>Dc", function() require("dap").continue() end, desc = "Start / continue" },
            { "<leader>Dl", function() require("dap").run_last() end, desc = "Run last" },
            { "<leader>Dx", function() require("dap").terminate() end, desc = "Stop debugging" },
            { "<leader>Du", function() require("dapui").toggle() end, desc = "Toggle debug UI" },
            { "<leader>De", function() require("dapui").eval() end, mode = { "n", "x" }, desc = "Evaluate expression" },
        },
        config = function()
            local dap, dapui = require("dap"), require("dapui")
            dapui.setup()
            require("nvim-dap-virtual-text").setup()
            require("mason-nvim-dap").setup({ ensure_installed = { "python", "codelldb", "delve" }, handlers = {} })
            dap.listeners.after.event_initialized["dapui"] = function() dapui.open() end
            dap.listeners.before.event_terminated["dapui"] = function() dapui.close() end
            dap.listeners.before.event_exited["dapui"] = function() dapui.close() end
            pcall(function() require("which-key").add({ { "<leader>D", group = "debug" } }) end)
        end,
    },
}
