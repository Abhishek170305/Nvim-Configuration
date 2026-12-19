-- mini.nvim = one maintained package that replaces ~12 plugins:
-- explorer, fuzzy picker, pairs, surround, textobjects, git diff, statusline, sessions, jump, icons...
-- (Don't want one module? Delete its block. Everything is loaded at startup; it is tiny.)
return {
    {
        "nvim-mini/mini.nvim",
        version = false,
        lazy = false,
        priority = 900,
        config = function()
            local map = vim.keymap.set
            local util = require("config.util")
            local root = util.root

            -- ===== Icons (also stands in for nvim-web-devicons) =====
            require("mini.icons").setup({ style = vim.g.have_nerd_font and "glyph" or "ascii" })
            MiniIcons.mock_nvim_web_devicons()

            -- ===== Statusline: mode, git branch, diagnostics, file, position =====
            require("mini.statusline").setup({ use_icons = vim.g.have_nerd_font })

            -- ===== Close buffers without closing the window layout =====
            require("mini.bufremove").setup()

            -- ===== Highlight TODO / FIXME / HACK / NOTE and #rrggbb colors =====
            local hi = require("mini.hipatterns")
            hi.setup({
                highlighters = {
                    fixme = { pattern = "%f[%w]()FIXME()%f[%W]", group = "MiniHipatternsFixme" },
                    bug = { pattern = "%f[%w]()BUG()%f[%W]", group = "MiniHipatternsFixme" },
                    hack = { pattern = "%f[%w]()HACK()%f[%W]", group = "MiniHipatternsHack" },
                    todo = { pattern = "%f[%w]()TODO()%f[%W]", group = "MiniHipatternsTodo" },
                    note = { pattern = "%f[%w]()NOTE()%f[%W]", group = "MiniHipatternsNote" },
                    hex_color = hi.gen_highlighter.hex_color(),
                },
            })

            -- ===== Jump to any visible text, in ANY window: <leader>j then type the label =====
            require("mini.jump2d").setup({
                mappings = { start_jumping = "<leader>j" },
                view = { dim = true, n_steps_ahead = 2 },
            })

            -- ===== Split/join arguments & arrays: gS toggles one-line <-> multi-line =====
            require("mini.splitjoin").setup()

            -- ===== File explorer: press - to browse like a buffer =====
            local MiniFiles = require("mini.files")
            MiniFiles.setup({
                mappings = { go_in = "<CR>", go_in_plus = "L", go_out = "_", go_out_plus = "H" },
            })
            map("n", "-", function() MiniFiles.open() end, { desc = "File explorer (cwd)" })
            map("n", "<leader>-", function()
                local name = vim.api.nvim_buf_get_name(0)
                MiniFiles.open(name ~= "" and name or nil, false)
            end, { desc = "File explorer (current file)" })

            -- ===== Fuzzy picker =====
            local MiniPick = require("mini.pick")
            local MiniExtra = require("mini.extra")
            MiniPick.setup()
            MiniExtra.setup()
            vim.ui.select = MiniPick.ui_select -- code actions etc. use the same picker

            local function in_root(name) return { source = { cwd = root(), name = name } } end
            local has_rg = vim.fn.executable("rg") == 1
            local function need_rg()
                if has_rg then return true end
                vim.notify("Install ripgrep (rg) for this search", vim.log.levels.WARN)
            end
            local TODO_RE = [[\b(TODO|FIXME|HACK|BUG|XXX)\b]]

            map("n", "<leader><leader>", function() MiniPick.builtin.buffers() end, { desc = "Open buffers" })
            map("n", "<leader>ff", function() MiniPick.builtin.files(nil, in_root("Files")) end, { desc = "Find file" })
            map("n", "<leader>fF", function()
                if not need_rg() then return end
                MiniPick.builtin.cli(
                    { command = { "rg", "--files", "--hidden", "--glob", "!**/.git/*", "--color=never" } },
                    in_root("Files (incl. hidden)")
                )
            end, { desc = "Find file (incl. hidden)" })
            map("n", "<leader>fg", function()
                MiniPick.builtin.grep_live({ tool = has_rg and "rg" or "git" }, in_root("Live grep"))
            end, { desc = "Search text in project" })
            map("n", "<leader>fG", function()
                if not need_rg() then return end
                local old = vim.env.RIPGREP_CONFIG_PATH
                vim.env.RIPGREP_CONFIG_PATH = vim.fn.stdpath("config") .. "/ripgreprc"
                vim.api.nvim_create_autocmd("User", {
                    pattern = "MiniPickStop", once = true,
                    callback = function() vim.env.RIPGREP_CONFIG_PATH = old end,
                })
                MiniPick.builtin.grep_live({ tool = "rg" }, in_root("Live grep (no build dirs)"))
            end, { desc = "Search text (skip build/vendor dirs)" })
            map("n", "<leader>fw", function()
                MiniPick.builtin.grep({ pattern = vim.fn.expand("<cword>") }, in_root("Word"))
            end, { desc = "Search word under cursor" })
            map("x", "<leader>fs", function()
                local lines = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = vim.fn.mode() })
                local text = vim.fn.escape(lines[1] or "", [[\^$.*+?()[]{}|]])
                vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "nx", false)
                MiniPick.builtin.grep({ pattern = text, tool = has_rg and "rg" or "git" }, in_root("Selection"))
            end, { desc = "Search selected text" })
            map("n", "<leader>ft", function()
                MiniPick.builtin.grep({ pattern = TODO_RE, tool = has_rg and "rg" or "git" }, in_root("TODO / FIXME"))
            end, { desc = "Find TODO / FIXME comments" })
            map("n", "<leader>fb", function() MiniPick.builtin.buffers() end, { desc = "Open buffers" })
            map("n", "<leader>fr", function() MiniExtra.pickers.oldfiles() end, { desc = "Recent files" })
            map("n", "<leader>fR", function() MiniExtra.pickers.oldfiles({ current_dir = true }) end, { desc = "Recent files (this project)" })
            map("n", "<leader>fm", function() MiniExtra.pickers.git_files({ scope = "modified" }) end, { desc = "Git-modified files" })
            map("n", "<leader>fh", function() MiniPick.builtin.help() end, { desc = "Help tags" })
            map("n", "<leader>fd", function() MiniExtra.pickers.diagnostic() end, { desc = "Diagnostics" })
            map("n", "<leader>fc", function() MiniExtra.pickers.commands() end, { desc = "Commands" })
            map("n", "<leader>f/", function() MiniExtra.pickers.buf_lines({ scope = "current" }) end, { desc = "Search lines in buffer" })
            map("n", "<leader>fl", function() MiniPick.builtin.resume() end, { desc = "Resume last search" })
            map("n", "<leader>fk", function() MiniExtra.pickers.keymaps() end, { desc = "Search keybindings" })
            map("n", "<leader>?", function() MiniExtra.pickers.keymaps() end, { desc = "Search ALL keymaps (leader/Ctrl/Alt)" })

            -- ===== Auto-pairs: insert mode only. Completion's <CR> is handled by blink =====
            require("mini.pairs").setup({ modes = { insert = true, command = false, terminal = false } })

            -- ===== Surround: sa add, sd delete, sr replace (e.g. saiw" wraps a word in quotes) =====
            require("mini.surround").setup()

            -- ===== Extra textobjects: af/if call, aa/ia argument, ab/ib bracket, aq/iq quote =====
            require("mini.ai").setup({
                n_lines = 500,
                custom_textobjects = {
                    B = MiniExtra.gen_ai_spec.buffer(), -- whole buffer: daB, yaB
                    I = MiniExtra.gen_ai_spec.indent(), -- indent block: dai, vii
                },
                mappings = { around_next = "", inside_next = "" }, -- keep Neovim's built-in an/in selection
            })

            -- ===== Git line markers (staging keys live in plugins/git.lua) =====
            local MiniDiff = require("mini.diff")
            MiniDiff.setup({ source = MiniDiff.gen_source.git() })

            -- ===== Sessions: remember open files/windows per project =====
            local MiniSessions = require("mini.sessions")
            MiniSessions.setup({
                autoread = false, autowrite = false, file = "",
                directory = vim.fn.stdpath("data") .. "/sessions",
            })
            local function session_name() return (root():gsub("[/\\:]", "__")) end
            map("n", "<leader>Ss", function() MiniSessions.write(session_name()) end, { desc = "Save session (this project)" })
            map("n", "<leader>SL", function()
                local name = session_name()
                if MiniSessions.detected[name] then MiniSessions.read(name)
                else vim.notify("No session saved for this project yet (<leader>Ss)", vim.log.levels.WARN) end
            end, { desc = "Load this project's session" })
            map("n", "<leader>Sl", function() MiniSessions.select("read") end, { desc = "Load a session (pick)" })
            map("n", "<leader>Sd", function() MiniSessions.select("delete") end, { desc = "Delete a session (pick)" })
        end,
    },
}
