# Neovim Config — fast, all-day coding setup

A complete Neovim setup built for daily software engineering: C/C++, Python, Go, Rust, Java, JS/TS, shell, SQL, Markdown and more.
**Tested on Neovim 0.13** (needs **0.11+**, 0.12+ recommended). Plugin manager: **lazy.nvim**.

> **Forgot a key? You have 4 safety nets:**
> 1. `Space` then wait — **which-key** pops up everything under the prefix.
> 2. `Space ?` (or `Space fk`) — fuzzy-search **every** keymap (Space, Ctrl, Alt…), with descriptions.
> 3. `Space H` or `F1` — the one-page **cheat sheet** inside Neovim (`CHEATSHEET.md`).
> 4. `Space fh` — search Neovim's help. `K` on any code = docs. `Space fc` = search every `:command`.

---

## Table of contents
1. [What changed vs. your old config](#1-what-changed-vs-your-old-config)
2. [Install](#2-install)
3. [Folder layout](#3-folder-layout)
4. [Plugin manager: lazy.nvim (and why)](#4-plugin-manager-lazynvim-and-why)
5. [Add / remove / update plugins](#5-add--remove--update-plugins)
6. [Plugin list + alternatives](#6-plugin-list--alternatives)
7. [Complete keymap reference](#7-complete-keymap-reference)
8. [Navigation guide: tabs and windows](#8-navigation-guide-tabs-and-windows)
9. [Daily workflows](#9-daily-workflows)
10. [Add a new language](#10-add-a-new-language)
11. [Extras: debugger, markdown, and your own](#11-extras-debugger-markdown-and-your-own)
12. [Vim essentials you may forget](#12-vim-essentials-you-may-forget)
13. [Troubleshooting](#13-troubleshooting)
14. [Roadmap: what to add as you grow](#14-roadmap-what-to-add-as-you-grow)

---

## 1. What changed vs. your old config

| Area | Before | Now |
|---|---|---|
| Plugin manager | `vim.pack` (built in, very new, no lazy-loading, no UI) | **lazy.nvim** (UI, lockfile, rollback, lazy-loading, profiler) |
| Adding a plugin | edit list + separate config | **drop one file in `lua/plugins/`** |
| Tabs | none (only `Alt+h/l`) | **bufferline: numbered tabs, `Alt+1…Alt+0`** |
| Windows | `Ctrl+h/j/k/l` one step at a time | **`Alt+w` letter on every window → any window in 1 step** (+ `Ctrl+hjkl` kept) |
| Terminal | split below/right | + toggle, floating, picker, file-folder terminal, close-confirmation |
| Git | basic | + stage/reset/preview hunks, quickfix, branches, line blame, lazygit, push/pull |
| Extras | — | statusline, TODO highlight, sessions, jump-anywhere, sticky function header, quickfix tools, folds, toggles |
| Help | which-key | + cheat sheet (`Space H`), keymap search, this README |

**Keys that moved** (to make room for consistent groups):

| Old | New | Why |
|---|---|---|
| `Space w` (save) | `Space W` (and `Ctrl+s` as before) | `Space w…` is now the **windows** menu |
| `Space u` (undo tree) | `Space uu` | `Space u…` is now **UI toggles** |
| `Space gb` (blame file) | `Space gf` | `Space gb` is now **branches picker** |
| `Space bd` | same key, but now keeps your window layout | uses `mini.bufremove` |

Everything else you had still works.

---

## 2. Install

### 2.1 Prerequisites (Arch Linux)
```bash
sudo pacman -S --needed neovim git base-devel ripgrep fd tree-sitter-cli \
     nodejs npm python go rust lazygit unzip curl
# A Nerd Font is needed for icons, e.g.:
sudo pacman -S --needed ttf-jetbrains-mono-nerd     # then select it in your terminal's font settings
```
| Tool | Needed for |
|---|---|
| `git` | plugin install/update, git features |
| `ripgrep` (`rg`) | fast text search (`Space fg`, `fG`, `fF`, `ft`) |
| `fd` | faster file finding (optional) |
| `tree-sitter-cli` + `gcc` | building syntax parsers (first start only) |
| `nodejs`/`npm`, `python`, `go`, `rust` | Mason installs some servers using these |
| `lazygit` | `Space gG` (optional) |
| Nerd Font | icons. **No Nerd Font?** set `vim.g.have_nerd_font = false` in `init.lua` |

Neovim version check: `nvim --version` → must be **0.11 or newer**.

### 2.2 Put the config in place
```bash
# 1) back up the old config and old plugin data
mv ~/.config/nvim ~/.config/nvim.bak
rm -rf ~/.local/share/nvim/site/pack/core        # old vim.pack plugins (safe to delete)

# 2) copy this folder
cp -r nvim ~/.config/nvim

# 3) start Neovim — lazy.nvim installs itself and every plugin (needs internet, ~1 minute)
nvim
```
On the first start you will see the Lazy window installing plugins and treesitter compiling parsers. Wait until it finishes, then **restart Neovim once**.

### 2.3 Install language servers & formatters
Inside Neovim:
```
:ToolsInstall        (or press  Space pi )
```
This installs every server and formatter listed in `lua/config/tools.lua` through Mason. Watch progress with `:Mason`.
Verify everything with `:checkhealth` (look for red ERROR lines; yellow WARNING for tools of languages you don't use is fine).

### 2.4 Terminal tips for Alt keys
`Alt+…` shortcuts need your terminal to send Alt properly:
* **kitty / alacritty / wezterm / foot / gnome-terminal / konsole**: work out of the box.
* **macOS Terminal/iTerm2**: set *Option key = Esc+* (Meta).
* **tmux**: add `set -sg escape-time 10` to `~/.tmux.conf` (otherwise Alt keys lag or act like Esc).
* Not sure it works? In Neovim insert mode press `Ctrl+v` then `Alt+1` — it should print `<M-1>`.

---

## 3. Folder layout
```
~/.config/nvim/
├── init.lua                  entry point (leader key, nerd-font flag, load order)
├── lazy-lock.json            exact plugin versions (commit this to git!)
├── CHEATSHEET.md             the one-pager shown by Space H
├── ripgreprc                 folders skipped by Space fG (node_modules, build, dist, target...)
└── lua/
    ├── config/               YOUR settings (no plugins needed)
    │   ├── options.lua       editor options
    │   ├── keymaps.lua       core keymaps (save, windows, quickfix, folds, toggles...)
    │   ├── autocmds.lua      automatic behaviours (yank flash, auto-reload, per-language indent...)
    │   ├── terminal.lua      terminals + compile/run current file (Space cr)
    │   ├── winpick.lua       the "press a letter to jump to any window" feature
    │   ├── tools.lua         ★ list of your languages (LSP servers + formatters)
    │   ├── extras.lua        ★ switch optional bundles on/off (debugger, markdown...)
    │   ├── commands.lua      :Cheatsheet  :ToolsInstall
    │   ├── cheatsheet.lua    floating cheat-sheet window
    │   ├── lazy.lua          plugin-manager bootstrap
    │   └── util.lua          shared helper (project root detection)
    ├── plugins/              ★ ONE FILE PER PLUGIN/FEATURE — every file here is auto-loaded
    │   ├── colorscheme.lua   moonfly
    │   ├── mini.lua          explorer, picker, statusline, pairs, surround, textobjects, sessions...
    │   ├── bufferline.lua    numbered tabs + Alt+1…0
    │   ├── completion.lua    blink.cmp + snippets
    │   ├── lsp.lua           language servers, diagnostics, LSP keys
    │   ├── format.lua        conform.nvim (formatting)
    │   ├── treesitter.lua    syntax highlight, folding, sticky function header
    │   ├── git.lua           fugitive + hunk/branch/commit keys
    │   └── which-key.lua     key popup + group names
    └── extras/               optional bundles (enabled from config/extras.lua)
        ├── dap.lua           debugger
        └── markdown.lua      rendered markdown
```
**Rule of thumb:** a *setting* → `lua/config/`. A *plugin* → its own file in `lua/plugins/`.

---

## 4. Plugin manager: lazy.nvim (and why)

| Manager | Verdict |
|---|---|
| **lazy.nvim** ✅ chosen | De-facto standard (by folke). Huge community, constant maintenance, nearly every plugin documents a lazy.nvim snippet. Lockfile + rollback (`:Lazy restore`), visual UI, startup profiler, lazy-loading by key/command/filetype/event. One file per plugin — easy to add/remove. |
| `vim.pack` (built-in, your old one) | Good idea long-term, but young: no lazy-loading, minimal UI, fewer conveniences. Revisit in a couple of years. |
| `mini.deps` | Its author has moved toward `vim.pack`; not recommended for new setups. |
| `packer.nvim` | **Unmaintained** — avoid. |
| `paq-nvim` | Maintained but minimal; no lazy-loading features. |

**Why you can trust it long-term:** lazy.nvim is pinned to its `stable` branch, plugin versions are pinned by `lazy-lock.json`, and updates only happen when *you* run `:Lazy update` — so nothing breaks behind your back.

### Daily plugin-manager commands
| Command / key | What it does |
|---|---|
| `Space pl` / `:Lazy` | open the plugin manager UI (press `?` inside for help) |
| `Space pu` / `:Lazy update` | update all plugins (writes new `lazy-lock.json`) |
| `Space ps` / `:Lazy sync` | install missing + remove unused + update |
| `Space pc` / `:Lazy clean` | remove plugins no longer in your config |
| `:Lazy restore` | **roll back** to the versions in `lazy-lock.json` (use after a bad update) |
| `Space pp` / `:Lazy profile` | see what slows startup |
| `:Lazy health` | check the plugin manager itself |

**Safe-update habit:** `git commit` your config → `Space pu` → test → if something broke, `:Lazy restore` (or `git checkout lazy-lock.json`).

---

## 5. Add / remove / update plugins

### Add a plugin (3 steps)
1. Create `lua/plugins/<name>.lua` that returns a table:
```lua
-- lua/plugins/flash.lua  (example)
return {
    {
        "folke/flash.nvim",           -- GitHub "user/repo"
        event = "VeryLazy",           -- when to load (see table below)
        opts = {},                    -- passed to require("flash").setup(opts)
        keys = {                      -- keys that also trigger loading
            { "gs", function() require("flash").jump() end, desc = "Flash jump" },
        },
    },
}
```
2. Restart Neovim — lazy.nvim installs it automatically (or run `:Lazy sync`).
3. Done. Its key shows up in which-key and in `Space ?`.

Most plugin READMEs have a "lazy.nvim" snippet — **paste it as-is** into a new file under `return { ... }`.

### When does a plugin load? (spec cheat sheet)
| Field | Meaning | Example |
|---|---|---|
| `lazy = false` | load at startup | colorscheme, mini.nvim |
| `event = "VeryLazy"` | just after UI appears | statusline-type plugins |
| `event = "InsertEnter"` | on first typing | completion |
| `event = { "BufReadPre", "BufNewFile" }` | when opening a file | LSP |
| `cmd = "Foo"` | when you run `:Foo` | Mason |
| `ft = "markdown"` | for that filetype | markdown renderer |
| `keys = { ... }` | when you press the key | most utilities |
| `dependencies = { "x/y" }` | also install/load these | libraries |
| `opts = { ... }` | settings (simple plugins) | `opts = { delay = 300 }` |
| `config = function() ... end` | custom setup code | complex plugins |
| `version = "*"` | use latest tagged release (safer) | bufferline |
| `branch = "main"` | follow a branch | treesitter |

### Remove a plugin
1. Delete its file in `lua/plugins/`.
2. Restart → `Space pc` (`:Lazy clean`).
No other file mentions it, so nothing else breaks. *(Exception: if you delete `mini.lua`, you lose the picker, explorer and statusline — other features call them. Delete a **block** inside `mini.lua` instead to drop single mini modules.)*

### Temporarily disable
Add `enabled = false,` to the spec.

### Replace the colorscheme
Edit `lua/plugins/colorscheme.lua`: change the repo and the `colorscheme` name. Popular choices: `folke/tokyonight.nvim`, `catppuccin/nvim` (name = "catppuccin"), `rebelot/kanagawa.nvim`, `ellisonleao/gruvbox.nvim`.

---

## 6. Plugin list + alternatives

| Plugin | Purpose | Why this one | Alternative if you dislike it |
|---|---|---|---|
| `folke/lazy.nvim` | plugin manager | standard, maintained | — |
| `bluz71/vim-moonfly-colors` | theme (yours) | kept | tokyonight, catppuccin |
| `nvim-mini/mini.nvim` | **12 tools in 1**: files explorer, fuzzy picker, statusline, pairs, surround, text-objects, git signs, sessions, jump, splitjoin, hipatterns, bufremove, icons | one actively maintained author, tiny, fast, consistent | telescope.nvim (picker), oil.nvim (explorer), lualine (statusline), nvim-autopairs, nvim-surround |
| `akinsho/bufferline.nvim` | numbered tab bar | most popular; supports numbering + `Alt+N` | `mini.tabline` (simpler, no numbers), `barbar.nvim` |
| `saghen/blink.cmp` | autocomplete | fastest, modern, simple | `nvim-cmp` (older, more setup) |
| `rafamadriz/friendly-snippets` | ready snippets (for/while/class…) for most languages | works with blink | LuaSnip + custom |
| `nvim-treesitter` (+ context) | accurate highlighting, folding, sticky function header | official | — |
| `neovim/nvim-lspconfig` | server configs | official | — |
| `mason-org/mason.nvim` | installs LSP/formatters | standard | install with pacman/npm/pip yourself |
| `stevearc/conform.nvim` | formatting | standard, falls back to LSP | `none-ls.nvim` |
| `folke/which-key.nvim` | shows keys as you type | great memory aid | `mini.clue` |
| `tpope/vim-fugitive` | full git client | 15+ years of reliability | `neogit`, `lazygit` (already integrated) |

Everything above is installed by lazy.nvim and pinned in `lazy-lock.json`.

---

## 7. Complete keymap reference

Notation: `Space` = leader. `A-` = Alt. `C-` = Ctrl. `n` = Normal mode unless stated.
Press `Space` and wait for the which-key popup to explore any group below.

### 7.1 Save / quit / editing
| Key | Action |
|---|---|
| `C-s` (normal+insert) / `Space W` | save |
| `Space Q` | quit all (asks about unsaved) |
| `C-c` (insert) | leave insert mode · (normal) clear search highlight |
| `A-j` / `A-k` | move line down/up |
| `J` / `K` (visual) | move selected block down/up |
| `<` / `>` (visual) | indent, keeps selection |
| `J` (normal) | join lines, cursor stays |
| `Space s` | replace the word under cursor in the whole file |
| `Space d{motion}` | delete without overwriting clipboard |
| `p` (visual) | paste over selection without losing clipboard |
| `C-d` / `C-u` | half page down/up, centered |
| `n` / `N` | next/previous search result, centered |
| `Space X` | `chmod +x` current file |
| `gcc` / `gc{motion}` / `gc` (visual) | comment line / motion / selection (built in) |
| `gS` | split/join arguments or arrays over lines |
| `sa` `sd` `sr` | surround add/delete/replace — `saiw"` wraps word in quotes, `sd"` removes, `sr"'` swaps `"`→`'` |
| `af` `if` | function **call** | 
| `aa` `ia` | argument |
| `ab` `ib` | brackets |
| `aq` `iq` | quotes |
| `aB` | whole buffer · `ai`/`ii` indent block (`daB`, `yaB`, `vii`) |

### 7.2 Edit helpers — `Space e`
| Key | Action |
|---|---|
| `Space ei` | reindent whole file |
| `Space e=` | reindent paragraph |
| `Space ew` | trim trailing whitespace |
| `Space ef` | copy file **name** |
| `Space ey` / `Space eY` | copy relative / absolute path |
| `Space ea` | copy whole file to system clipboard |

### 7.3 Find — `Space f` (fuzzy picker; type to filter, `Enter` open, `Esc` cancel, `C-n/C-p` move)
| Key | Action |
|---|---|
| `Space Space` / `Space fb` | open buffers |
| `Space ff` | find file in project |
| `Space fF` | find file **including hidden** files (`.env`, `.github`…) |
| `Space fg` | live grep (search text in project) |
| `Space fG` | live grep **skipping build/vendor dirs** (edit `ripgreprc` to change list) |
| `Space fw` | search word under cursor |
| `Space fs` (visual) | search the selected text |
| `Space ft` | list all `TODO / FIXME / HACK / BUG` |
| `Space fr` / `Space fR` | recent files (everywhere / this project) |
| `Space fm` | git-modified files |
| `Space fh` | help tags |
| `Space fd` | diagnostics (errors/warnings) |
| `Space fc` | commands |
| `Space f/` | search lines in current file |
| `Space fl` | resume last search |
| `Space fk` / `Space ?` | search all keybindings |
| `-` / `Space -` | file explorer (cwd / at current file). In explorer: `Enter` open, `L` go in, `H`/`_` go out, edit names like text then `=` to apply changes, `q` close |
| `Space j` | jump to any visible word/char in **any window** (type the label letters) |

### 7.4 Tabs (buffers) — see §8
| Key | Action |
|---|---|
| `A-1` … `A-9`, `A-0` | go to tab 1…9, **0 = tab 10** (also works inside a terminal) |
| `A-h` / `A-l` | previous / next tab |
| `A-q` / `Space bd` | close current tab (window layout stays) |
| `Space bb` | back to last tab |
| `Space bn` | new empty buffer |
| `Space bp` | pin/unpin tab |
| `Space bP` / `Space bD` | pick a tab by letter / pick one to close |
| `Space bo` | close all other tabs |
| `Space bl` / `Space br` | close tabs left / right |
| `Space b<` / `Space b>` | move tab left / right |

### 7.5 Windows — see §8
| Key | Action |
|---|---|
| **`A-w` / `Space ww`** | **letter label on every window → press it → jump there** |
| `C-h` `C-j` `C-k` `C-l` | move to left/down/up/right neighbour |
| `C-arrows` | resize window |
| `Space wx` | swap this window's file with a picked window |
| `Space wv` / `Space ws` | split vertical / horizontal |
| `Space wc` / `Space wo` | close window / keep only this one |
| `Space wm` | maximize / restore |
| `Space w=` | equalize sizes |
| `Space wp` | previous window |
| `Space wr` | rotate windows |
| `Space wH/J/K/L` | move window to far left/bottom/top/right |

### 7.6 Code, LSP & diagnostics
| Key | Action |
|---|---|
| `gd` / `gD` / `gy` | definition / declaration / type definition |
| `grr` / `gri` / `gO` | references / implementations / outline *(Neovim built-in)* |
| `K` | hover docs *(built in)* |
| `C-k` (insert) | show function-argument hints |
| `Space lh` / `lH` | hover / signature help |
| `Space ln` | rename symbol (everywhere) |
| `Space la` | code action (fixes, imports…) — also in visual |
| `Space le` | show diagnostic on this line |
| `Space lr` `ld` `li` `lt` | pickers: references, definitions, implementations, type definitions |
| `Space ls` / `Space lS` | symbols in file / in project |
| `Space lI` | LSP status (health) |
| `Space lR` | restart LSP |
| `]d` `[d` | next/prev diagnostic |
| `]e` `[e` | next/prev **error** |
| `]w` `[w` | next/prev **warning** |
| `[x` | jump to start of the current function/class |
| `Space cf` | format file (visual: selection) |
| `Space uf` | toggle format-on-save |
| `Space uh` | toggle inlay hints |
| Completion | `C-Space` open · `C-n`/`C-p` or arrows select · `Enter` accept · `C-e` close · `Tab`/`S-Tab` next/prev snippet field · `C-b`/`C-f` scroll docs |

### 7.7 Run & terminal — `Space c`, `Space t`
| Key | Action |
|---|---|
| `Space cr` | **save + compile + run** current file (C, C++, Python, Go, Rust, Java, JS, TS, Lua, Bash) |
| `Space cm` | run `make` at project root |
| `Space cc` | repeat last run |
| `A-t` / `Space tt` | show/hide the bottom terminal (keeps the shell alive) — also works from inside a terminal |
| `A-\` / `Space tf` | floating terminal (toggle) — also from inside a terminal |
| `Space th` / `Space tv` | new terminal below / right (project root) |
| `Space td` | new terminal in the **current file's folder** |
| `Space tp` | pick an existing terminal from a list |
| `Space tx` | close terminal (asks if a program is running) |
| *inside terminal:* `Esc Esc` or `C-\ C-\` | go to Normal mode (to scroll/copy). `i` returns to typing |
| *inside terminal:* `A-h/j/k/l` | jump to the window left/down/up/right |
| *inside terminal:* `A-w`, `A-1…0` | pick any window · switch tab |

Add a language runner: edit the `runners` table in `lua/config/terminal.lua` (one line).

### 7.8 Git — `Space g`
| Key | Action |
|---|---|
| `Space gg` | git status (fugitive; in it: `s` stage, `u` unstage, `cc` commit, `=` expand diff, `q` close) |
| `Space gG` | **lazygit** in a floating window (full TUI git) |
| `Space gd` | side-by-side diff of this file |
| `Space gf` | blame whole file |
| `Space gB` | blame **current line** (shown as a message) |
| `Space gl` | git log graph |
| `Space gP` / `Space gu` | push / pull |
| `Space gp` | preview changed hunks (overlay of old text) |
| `Space gs` | **stage hunk** under cursor |
| `Space gr` | **reset hunk** (discard change) under cursor |
| `Space gq` | send all hunks to quickfix |
| `Space gh` | pick a hunk to jump to |
| `Space gc` / `Space gC` | pick commit / commits of this file |
| `Space gb` | pick branch |
| `[h` `]h` | previous/next hunk |
| `ghgh` / `gHgH` | stage / reset hunk (the keys behind `gs`/`gr`); also `gh{motion}` for ranges, visual `gh`/`gH` |

### 7.9 Quickfix & location list — `Space q`
Quickfix is the list of "places" (grep results, errors, hunks). Walk it with `[q` / `]q`.
| Key | Action |
|---|---|
| `Space qo` / `qc` / `qt` | open / close / toggle |
| `Space qx` | clear |
| `Space ql` | toggle location list |
| `dd` (inside list) or `Space qr` | remove the item under the cursor |
| `Space qd` | all diagnostics → quickfix |
| `Enter` (inside list) | jump to item |
| Tip | `:cdo s/old/new/g \| update` = replace across every quickfix item |

### 7.10 Folds — `Space z`
| Key | Action |
|---|---|
| `Space zo` / `Space zc` | open / close **all** folds |
| `Space za` | toggle fold under cursor |
| `Space zf` | **focus**: fold everything, open just the current block |
| `zR` `zM` `za` `zo` `zc` | classic Vim fold keys, also work |

### 7.11 Sessions — `Space S`
| Key | Action |
|---|---|
| `Space Ss` | save session of this project (open files + layout) |
| `Space SL` | load this project's session |
| `Space Sl` | pick any session to load |
| `Space Sd` | delete a session |

### 7.12 UI toggles — `Space u`
`uf` format-on-save · `uw` wrap · `un` relative numbers · `us` spell · `ud` diagnostics · `uh` inlay hints · `uu` undo tree · `um` markdown rendering *(extra)*

### 7.13 Plugins & tools — `Space p`
`pl` Lazy · `pu` update · `ps` sync · `pc` clean · `pp` profile · `pm` Mason · `pi` install all language tools · `pe` open your config folder

### 7.14 Misc
| Key | Action |
|---|---|
| `Space H` / `F1` | cheat sheet |
| `Space re` | restart Neovim |
| `Space ?` | search all keymaps |

### 7.15 Debugger *(only if you enable the `dap` extra)*
`F5` start/continue · `F9` breakpoint · `F10` step over · `F11` step into · `Shift+F11` step out · `Space Db` breakpoint · `DB` conditional · `Dc` continue · `Dl` run last · `Dx` stop · `Du` UI · `De` evaluate expression.

### 7.16 Mapping from the GitHub config you compared with
You asked for those features; here they are **in your existing `Space f…` convention** (you keep `Space ff`, not `Space pf`):

| GitHub key | Feature | Here |
|---|---|---|
| `Space pF` | hidden files | `Space fF` |
| `Space pG` | grep excluding build files | `Space fG` |
| `Space ps` (visual) | search selection | `Space fs` (visual) |
| `Space pR` | recent files in project | `Space fR` |
| `Space pm` | git-modified files | `Space fm` |
| `Space pk` | search keybindings | `Space fk` (and `Space ?`) |
| `Space ef` / `e=` | copy filename / reindent paragraph | same |
| `Space tf` | toggle format on save | `Space uf` (`Space tf` = floating terminal here) |
| `Space lI` / `lD` | LSP status / line diagnostics | `Space lI` / `Space le` |
| `Space lE` / `lw` / `lW` | prev error / next warn / prev warn | `[e` / `]w` / `[w` (plus `]e`) |
| `Space tr` | terminal at project root | `Space th` / `Space tv` (both open at root) |
| `Space tp` / `tt` | pick / toggle terminal | same (`tt` also `A-t`) |
| `C-\ C-\` | exit terminal mode | same (also `Esc Esc`) |
| terminal close confirm | — | `Space tx` asks if a process runs |
| `gp gs gr gq gh gc gb gB` | git hunks, commits, branches, blame line | same keys |
| `qo qc qx ql qr` | quickfix tools | same |
| `zo zc za zf` | folds | same (`Space z…`) |
| `Ss` / `Sl` | sessions | same |

---

## 8. Navigation guide: tabs and windows

### Tabs = open files (numbered)
Open files appear at the top as numbered tabs: ` 1 main.c   2 utils.c   3 Makefile `.
* **`Alt+3`** → jump straight to tab 3. **`Alt+0`** → tab 10.
* `Alt+h` / `Alt+l` → neighbours. `Alt+q` → close tab (your split layout is **not** destroyed).
* The bar is hidden while only one file is open.
* Terminals are intentionally **not** tabs (they would shift your numbers) — use `Alt+t` / `Space tp`.

### Windows = splits on screen (your "4 buffers in 4 windows" case)
Layout example:
```
┌────────┬────────┐
│   A    │   B    │     You are in A and want D.
├────────┼────────┤     OLD way:  Ctrl-w j  then  Ctrl-w l   (2 steps)
│   C    │   D    │     NOW:      Alt+w  then press D's letter   (1 jump, any window)
└────────┴────────┘
```
1. Press **`Alt+w`** (or `Space ww`). A big letter pops up in the middle of every window.
2. Press the letter of the window you want. You're there. `Esc` cancels.

Other ways:
* Neighbour windows: `Ctrl+h/j/k/l` (single step).
* **`Space j`** jumps the **cursor to any visible text** in any window (labels appear on words).
* `Space wx` swaps files between two windows. `Space wm` maximizes one temporarily.
* From a terminal: `Alt+h/j/k/l` or `Alt+w`.
* Mouse also works (`mouse = "a"`): click a window, drag borders.

---

## 9. Daily workflows

**Open a project and resume work**
```
cd ~/code/myapp && nvim          # or: nvim .
Space SL                         # restore last session (files + layout)     [first time: Space ff]
```
**Find and edit**
```
Space ff  → file name           Space fg → text anywhere        Space fw → word under cursor
Space ls  → jump to function in file       Space lS → function anywhere in project
gd → definition, C-o → back     grr → who uses this?            Space ln → rename everywhere
```
**Write code faster**: type → `Enter` accepts completion → `Tab` jumps between snippet fields. Type `for`, `if`, `fn`, `class`… and choose the *snippet* entry. `Ctrl+k` in insert mode shows argument hints. `Space la` offers fixes/imports.

**Run it**: `Space cr` (single file) · `Space cm` (make) · `Space cc` (again). Output opens in a terminal below; `Alt+t` hides/shows it.

**Fix errors**: `]e` next error → `Space la` quick-fix → `Space cf` format. All at once: `Space qd` (quickfix) then `]q` through them, or `Space fd`.

**Commit**
```
Space gs / gr   stage or discard hunks while reviewing        Space gq  list of all changes
Space gg        status → s stage · cc commit · q close        Space gP  push       Space gG  lazygit
```
**Refactor across files**: use `Space ln` (LSP rename) when possible; otherwise `Space fg` the old name, send results to quickfix, then `:cdo s/old/new/g | update`.

**Big file**: `Space zc` fold everything → `Space zf` focus one function; `[x` jumps to the function start; sticky header shows where you are.

**Compare / history**: `Space gd` diff · `Space gf` blame · `Space gB` who wrote this line · `Space gC` commits of this file.

**Quick notes while coding**: write `TODO:` or `FIXME:` — they're highlighted, and `Space ft` lists all of them.

**Config tweak**: `Space pe` opens the config folder; save; `Space re` restarts.

---

## 10. Add a new language
Example: add **PHP**.
1. `lua/config/tools.lua` → in `servers` add `intelephense = "intelephense"` (left = lspconfig server name — see `:help lspconfig-all`, right = Mason package name — see `:Mason`).
2. Formatter: add its Mason name to `formatters` and map it in `lua/plugins/format.lua` → `formatters_by_ft = { php = { "pint" } }`.
3. Syntax: add `"php"` to the parser list in `lua/plugins/treesitter.lua`.
4. Run: add `php = function(f) return "php " .. f end,` to `runners` in `lua/config/terminal.lua`.
5. Restart → `:ToolsInstall`. Done.
Servers are only enabled when their program is installed, so unused entries never cause errors.

**Per-project settings**: put a `.editorconfig` in the project (indent size etc. — Neovim reads it natively), or a `.nvim.lua` (Neovim asks once whether to trust it).

---

## 11. Extras: debugger, markdown, and your own
Open `lua/config/extras.lua` and remove the `--` in front of a name:
```lua
return {
    "dap",
    "markdown",
}
```
Restart → plugins install. They're **off by default** to keep the base lean and stable.
* `dap` — breakpoints/stepping/variables for Python (debugpy), C/C++/Rust (codelldb), Go (delve). Adapters are fetched by Mason. Use `F5` to start. Python needs `python -m pip install debugpy` only if Mason's copy fails.
* `markdown` — rendered headings/tables/code in the editor, `Space um` toggles.

**Make your own extra:** copy `lua/extras/markdown.lua` to `lua/extras/<name>.lua`, edit, add `"<name>"` to `extras.lua`. Same format as any plugin file.

---

## 12. Vim essentials you may forget
| Goal | Keys |
|---|---|
| Move by word / end of word / back | `w` / `e` / `b` |
| Start / end of line · first non-blank | `0` / `$` · `^` |
| Top / bottom of file · line 42 | `gg` / `G` · `42G` |
| Next/previous blank-line block | `}` / `{` |
| Matching bracket | `%` |
| Jump back / forward in history | `C-o` / `C-i` |
| Change inside quotes / brackets / word | `ci"` `ci(` `ciw` |
| Delete a line / yank a line / paste | `dd` / `yy` / `p` |
| Delete to end of line | `D` |
| Repeat last change | `.` |
| Undo / redo | `u` / `C-r` |
| Select char / line / block | `v` / `V` / `C-v` |
| Search / next / previous / word under cursor | `/text` `n` `N` `*` |
| Replace in file | `:%s/old/new/g` (add `c` to confirm each) |
| Run a command on matching lines | `:g/pattern/d` |
| Record / play macro | `qa` … `q` / `@a` (`@@` = again) |
| Open file under cursor | `gf` |
| Increment number | `C-a` / `C-x` |
| Multiple edits on many lines | `C-v` select a column → `I` type → `Esc` |
| Help on anything | `:help topic` (`Space fh` to search) |
| Quit without saving | `:q!` |

---

## 13. Troubleshooting

| Problem | Fix |
|---|---|
| Boxes / `?` instead of icons | install a Nerd Font and set it in the terminal, or `vim.g.have_nerd_font = false` in `init.lua` |
| `Alt+number` does nothing | see §2.4 (terminal must send Alt; tmux `escape-time`). Test with `Ctrl+v` `Alt+1` in insert mode |
| `Alt+number` shows the wrong tab | tab numbers are *positions* in the bar (left→right), not buffer ids |
| Treesitter errors on first start | `sudo pacman -S tree-sitter-cli gcc`, then `:TSUpdate` |
| No completion / `blink` warning about binary | needs internet once to download its fast binary; otherwise it falls back to Lua automatically |
| LSP not attaching | `:ToolsInstall`, then `:checkhealth vim.lsp` (or `Space lI`); check `:Mason` for failed installs (Mason needs `npm`/`python`/`go`/`cargo` for some servers) |
| Formatting does nothing | `:ConformInfo` shows which formatter is used; install it via `:Mason` |
| `Space fg` says install ripgrep | `sudo pacman -S ripgrep` |
| Plugin broke after update | `:Lazy restore` |
| Something is slow | `:Lazy profile` and `:checkhealth` |
| Start fresh (nuclear) | `rm -rf ~/.local/share/nvim ~/.local/state/nvim ~/.cache/nvim` then start `nvim` (config is untouched) |
| Which key is that? | `Space ?`, or `:verbose map <key>` shows where it was defined |
| Error messages | `:messages` shows the log; `:Lazy log` for plugin updates |

**Health check, any time:** `:checkhealth`.

---

## 14. Roadmap: what to add as you grow
Add each as a file in `lua/plugins/` (or `lua/extras/`). Suggested order:

| Need | Plugin idea |
|---|---|
| Debugging | `"dap"` extra (already included) |
| Run tests with one key (pytest/jest/go test…) | `nvim-neotest/neotest` |
| Diagnostics/Todo panel | `folke/trouble.nvim` |
| Better refactor / search&replace across project | `MagicDuck/grug-far.nvim` |
| Docker / Kubernetes / YAML schemas | LSP `dockerls`, `yamlls` (add to `tools.lua`), `b0o/SchemaStore.nvim` |
| REST/HTTP client (API work) | `mistweaverco/kulala.nvim` (treesitter `http` parser is already installed) |
| Database client | `kristijanhusak/vim-dadbod-ui` |
| Sticky git blame inline | `mini.diff` + `:Git blame`, or `f-person/git-blame.nvim` |
| Markdown preview in browser | `iamcco/markdown-preview.nvim` |
| Faster motions (`s` + 2 chars) | `folke/flash.nvim` (note: `s` conflicts with surround's `sa/sd/sr`; map to `gs` instead) |
| AI assistance | Claude Code in a terminal split (`Space tv`, run `claude`) |
| Per-language projects (Java) | `mfussenegger/nvim-jdtls` for full Java support |
| Tmux pane navigation | `christoomey/vim-tmux-navigator` |

**Keep it healthy:** commit `~/.config/nvim` to git (including `lazy-lock.json`), update plugins on a schedule (e.g. monthly) with `Space pu`, and roll back with `:Lazy restore` if needed.

Happy coding! 🚀
