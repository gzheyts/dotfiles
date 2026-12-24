-- Plugin spec for lazy.nvim
-- :help lazy.nvim :help lazy.nvim.txt
-- Each entry: { "owner/repo", config = ..., keys = ..., opts = ... }
-- Each section explains: why this plugin, what it replaces, key config choices.
-- Plugins ported from ~/.vimrc are annotated with their source section.
--
-- Pre-flight rulings (overrides from plan):
--   - Fugitive: NO keys block  (,+gs owned by keymaps.lua → :shell)
--   - gv.vim:   NO keys block  (,+gv owned by keymaps.lua → glow)
--   - Bookmarks: reuse vim path ($XDG_DATA_HOME/vim/bookmarks)

local xdg_data = vim.fn.stdpath("data") -- ~/.local/share/nvim
local vim_data = os.getenv("XDG_DATA_HOME") or (os.getenv("HOME") .. "/.local/share")

return {
    ---------------------------------------------------------------------------
    -- Colorschemes
    ---------------------------------------------------------------------------
    { "folke/tokyonight.nvim",          name = "tokyonight" },
    { "catppuccin/nvim",                name = "catppuccin" },
    {
        "sainnhe/gruvbox-material",
        name = "gruvbox-material",
        priority = 1000,
        init = function()
            vim.g.gruvbox_material_comment_italics = false
        end,
        config = function()
            vim.cmd.colorscheme("gruvbox-material")
        end,
    },

    ---------------------------------------------------------------------------
    -- mini.nvim — library of optional Lua modules
    -- Commenting, indent guides, icons, and more — install only what you use.
    -- https://github.com/echasnovski/mini.nvim
    -- :help mini.nvim
    ---------------------------------------------------------------------------
    {
        "echasnovski/mini.nvim",
        version = "*",
        config = function()
            -- mini.comment: gcc/gc to toggle comments (Normal/Visual)
            require("mini.comment").setup({
                options = { custom_commentstring = function()
                    return vim.bo.commentstring
                end },
            })

            -- mini.indentscope: vertical guides at each indent level
            require("mini.indentscope").setup({
                draw = { animation = require("mini.indentscope").gen_animation.none() },
            })

            -- mini.icons: filetype icons (used by nvim-tree, lualine, etc.)
            require("mini.icons").setup()
        end,
    },

    ---------------------------------------------------------------------------
    -- Treesitter
    -- Replaces regex-based syntax highlighting (slow, fragile) with a parser
    -- that understands the syntax tree. Also handles indentation based on AST.
    -- Installed parsers: markdown, yaml, json, sql, bash, vim, lua (what I
    -- actually edit). :TSInstall <lang> to add more.
    -- https://github.com/nvim-treesitter/nvim-treesitter
    -- :help treesitter :help :TSUpdate :help treesitter-highlight
    ---------------------------------------------------------------------------
    {
        "nvim-treesitter/nvim-treesitter",
        build = ":TSUpdate",
        event = { "BufReadPost", "BufNewFile" },
        config = function()
            require("nvim-treesitter.config").setup({
                ensure_installed = {
                    "markdown",
                    "markdown_inline",
                    "yaml",
                    "json",
                    "bash",
                    "sql",
                    "vim",
                    "lua",
                    "java",
                },
                highlight = { enable = true },
                indent = { enable = true },
            })
        end,
    },

    ---------------------------------------------------------------------------
    -- Statusline
    -- Lualine replaces Vim's built-in statusline with a modern, customizable
    -- segmented bar. Dynamic theme: the ColorScheme autocommand re-applies
    -- lualine.setup() with vim.g.colors_name as the theme, so the statusline
    -- always matches the active colorscheme.
    -- https://github.com/nvim-lualine/lualine.nvim
    -- :help lualine
    ---------------------------------------------------------------------------
    {
        "nvim-lualine/lualine.nvim",
        event = "VeryLazy",
        config = function()
            local lualine = require("lualine")
            local function lualine_opts()
                return {
                    options = {
                        theme = vim.g.colors_name or "auto",
                        component_separators = { left = "", right = "" },
                        section_separators = { left = "", right = "" },
                    },
                    sections = {
                        lualine_z = {
                            "location",
                            function() return require("opencode").statusline() end,
                        },
                    },
                }
            end

            lualine.setup(lualine_opts())

            vim.api.nvim_create_autocmd("ColorScheme", {
                callback = function()
                    pcall(function()
                        lualine.setup(lualine_opts())
                    end)
                end,
            })
        end,
    },

    ---------------------------------------------------------------------------
    -- OpenCode
    -- Mention, quickfix, reload, and statusline for the OpenCode TUI.
    -- nvim + opencode must share the same cwd for the IDE lock to reach the TUI.
    -- https://github.com/nickjvandyke/opencode.nvim
    -- :help opencode.nvim
    ---------------------------------------------------------------------------
    {
        "nickjvandyke/opencode.nvim",
        event = "VeryLazy",
        config = function()
            vim.g.opencode_opts = {}
            -- <leader>o* — namespace «opencode»; bare ',' уже ждёт timeoutlen (~50 leader-мапов).
            -- Вторые клавиши — только не-motion: o (строка), f (файл; жертва — <leader>o+f{char}).
            vim.keymap.set("n", "<leader>oo", function() return require("opencode").operator() .. "_" end,
                { desc = "Mention line to OpenCode",   expr = true })
            vim.keymap.set({ "n", "x" }, "<leader>o", function() return require("opencode").operator() end,
                { desc = "Mention motion to OpenCode", expr = true })
            vim.keymap.set("n", "<leader>of", function()
                local path = vim.api.nvim_buf_get_name(0)
                if path ~= "" then
                    require("opencode").mention(path)
                end
            end, { desc = "Mention current file to OpenCode" })
        end,
    },

    ---------------------------------------------------------------------------
    -- File tree
    -- NERDTree replaces netrw for directory browsing. Familiar keybindings
    -- for Vim veterans: <F4> toggle, <leader>nl reveal current file.
    -- Auto-closes when it's the last window (zen-like browsing).
    -- ~/.vimrc:263  <F4> NERDTreeToggle, <leader>nl NERDTreeFind
    -- https://github.com/preservim/nerdtree
    -- :help NERDTree
    ---------------------------------------------------------------------------
    {
        "preservim/nerdtree",
        dependencies = { "Xuyuanp/nerdtree-git-plugin" }, -- git status icons in tree
        keys = {
            { "<F4>",   "<cmd>NERDTreeToggle<cr>", desc = "Toggle file tree" },
            { "<M-1>",  "<cmd>NERDTreeToggle<cr>", desc = "Toggle file tree" },
            { "<leader>nl", "<cmd>NERDTreeFind<cr>", desc = "Find file in tree" },
        },
        config = function()
            vim.g.NERDTreeWinSize = 35
            vim.g.NERDTreeQuitOnOpen = 1
            vim.g.NERDTreeAutoDeleteBuffer = 1
            vim.g.NERDTreeMinimalUI = 1
            vim.g.NERDTreeShowHidden = 1

            -- Auto-close NERDTree when it's the last window
            vim.api.nvim_create_autocmd("BufEnter", {
                nested = true,
                callback = function()
                    if #vim.api.nvim_list_wins() == 1
                        and vim.api.nvim_buf_get_option(0, "filetype") == "nerdtree"
                        then
                            vim.cmd.quit()
                        end
                    end,
                })
            end,
        },

        ---------------------------------------------------------------------------
        -- Fuzzy finder (replaces fzf.vim / CtrlP)
        -- Fzf-lua wraps fzf inside Neovim — files, buffers, lines, commands, etc.
        -- Uses ripgrep for file listing (--hidden, gitignore-aware).
            -- Keys like <C-p> are defined here so lazy.nvim loads fzf-lua on first use.
            -- ~/.vimrc:277-303  Same keybindings: <C-p>, <leader>ff/fl/fb/fc/fw/fm
            -- https://github.com/ibhagwan/fzf-lua
            -- :help fzf-lua :help :FzfLua
            ---------------------------------------------------------------------------
            {
                "ibhagwan/fzf-lua",
                keys = {
                    { "<c-p>", "<cmd>FzfLua files<cr>", desc = "Find files" },
                    { "<leader>ff", "<cmd>FzfLua files<cr>", desc = "Find files" },
                    { "<leader>fl", "<cmd>FzfLua lines<cr>", desc = "Lines in buffers" },
                    { "<leader>fb", "<cmd>FzfLua buffers<cr>", desc = "Buffers" },
                    { "<leader>fc", "<cmd>FzfLua command_history<cr>", desc = "Command history" },
                    { "<leader>fw", "<cmd>FzfLua windows<cr>", desc = "Windows" },
                    { "<leader>fm", "<cmd>FzfLua oldfiles<cr>", desc = "Recent files" },
                    { "<leader>fg", "<cmd>FzfLua live_grep<cr>", desc = "Grep (live)" },
                    { "<leader>fG", "<cmd>FzfLua grep<cr>", desc = "Grep (project)" },
                },
                config = function()
                    local fzf_cmd = "rg --files --hidden --follow --glob '!.git/*'"
                    if vim.fn.executable("rg") == 1 then
                        vim.env.FZF_DEFAULT_COMMAND = fzf_cmd
                    end
                    require("fzf-lua").setup({
                        winopts = { width = 0.9, height = 0.6 },
                    })
                end,
            },

            ---------------------------------------------------------------------------
            -- Motion (replaces easymotion + incsearch)
            -- Flash.nvim provides jump-to-anywhere motion — type ,, then a letter.
            -- Search mode and char mode are disabled: / and ? stay vanilla, s/ftFT
            -- remain untouched (quick-scope handles f/F highlighting instead).
            -- ~/.vimrc:88,136  easymotion via <leader><leader> prefix
            -- https://github.com/folke/flash.nvim
            -- :help flash.nvim
            ---------------------------------------------------------------------------
            {
                "folke/flash.nvim",
                keys = {
                    { "<leader><leader>", mode = { "n", "x", "o" }, desc = "Flash jump" },
                },
                config = function()
                    require("flash").setup({
                        modes = {
                            search = { enabled = false }, -- keep / and ? vanilla
                            char = { enabled = false },  -- s/ftFT kept vanilla for quick-scope
                        },
                    })
                    -- Map ,, to flash jump (equivalent to ,,w / easymotion prefix)
                    vim.keymap.set({ "n", "x", "o" }, "<leader><leader>", function()
                        require("flash").jump()
                    end, { desc = "Flash jump" })
                end,
            },

            ---------------------------------------------------------------------------
            -- Markdown preview (in-buffer, no browser)
            -- Renders markdown syntax (headings, bold, code blocks) directly in the
            -- buffer with syntax-aware concealing. No external preview server needed.
            -- Loads only for Markdown filetypes (ft = "markdown").
            -- https://github.com/MeanderingProgrammer/render-markdown.nvim
            -- :help render-markdown
            ---------------------------------------------------------------------------
            {
                "MeanderingProgrammer/render-markdown.nvim",
                ft = { "markdown" },
                keys = {
                    { "<leader>t", "<cmd>RenderMarkdown toggle<cr>", desc = "Toggle markdown render", mode = "n" },
                },
                config = function()
                    require("render-markdown").setup({})
                end,
            },

            ---------------------------------------------------------------------------
            -- Vimwiki
            -- Personal wiki for .notes files at ~/Yandex.Disk/notes/. global_ext=0
            -- prevents vimwiki from claiming every .md file on the system — only files
            -- under configured wiki paths get the vimwiki filetype.
            -- https://github.com/vimwiki/vimwiki
            -- :help vimwiki
            ---------------------------------------------------------------------------
            {
                "vimwiki/vimwiki",
                lazy = false,
                init = function()
                    vim.g.vimwiki_folding = "list"
                    vim.g.vimwiki_global_ext = 0
                    -- Use vim.cmd to ensure proper VimL dict/list types (empty dict {} in Lua
                    -- doesn't become a Vim Dictionary, which breaks vimwiki's internal extend())
                    -- :help vimwiki  https://github.com/vimwiki/vimwiki
                    vim.cmd([[
                    let g:vimwiki_list = [{}, {'path': '~/Yandex.Disk/notes', 'ext': '.notes'}]
                    ]])
                end,
            },

            ---------------------------------------------------------------------------
            -- Markdown preview (browser)
            -- Opens a Firefox private window with rendered HTML that syncs scroll
            -- position with the Neovim buffer. Dark theme, auto-closes when buffer
            -- is hidden. Useful for checking complex formatting before publishing.
            -- https://github.com/iamcco/markdown-preview.nvim
            -- :help markdown-preview
            ---------------------------------------------------------------------------
            {
                "iamcco/markdown-preview.nvim",
                build = "cd app && yarn install --frozen-lockfile --production",
                lazy = false,
                init = function()
                    vim.g.mkdp_auto_start = 0
                    vim.g.mkdp_auto_close = 1
                    vim.g.mkdp_refresh_slow = 1
                    vim.g.mkdp_theme = "dark"
                    -- mkdp_browserfunc must be a Vim function name (string) — the Node.js
                        -- server calls it via nvim.call(funcname, [url]).
                        -- :help mkdp_browserfunc (markdown-preview.nvim docs)
                        vim.cmd([[
                        function! OpenMarkdownPreview(url) abort
                        call jobstart(['firefox', '--private-window', a:url])
                        endfunction
                        ]])
                        vim.g.mkdp_browserfunc = "OpenMarkdownPreview"
                    end,
                    config = function()
                        -- <Plug>MarkdownPreviewToggle is a buffer-local mapping created by the
                        -- plugin on BufEnter for markdown files. Neovim resolves <Plug> mappings
                        -- in the current buffer's context, so a global F3 mapping works.
                        vim.keymap.set("n", "<F3>", "<Plug>MarkdownPreviewToggle", { desc = "Toggle markdown preview (browser)" })
                    end,
                },

                ---------------------------------------------------------------------------
                -- Undo tree
                -- Visual history of all changes — branches, timestamps, the linear undo
                -- list shown as a tree. Configured for left split, 40-char width, auto-focus
                -- on toggle, and a compact diff panel.
                -- https://github.com/mbbill/undotree
                -- :help undotree :help :UndotreeToggle
                ---------------------------------------------------------------------------
                {
                    "mbbill/undotree",
                    keys = {
                        { "<F5>", "<cmd>UndotreeToggle<cr>", desc = "Toggle undo tree" },
                    },
                    config = function()
                        vim.g.undotree_WindowLayout = 2         -- left split
                        vim.g.undotree_SplitWidth = 40
                        vim.g.undotree_SetFocusWhenToggle = 1   -- focus on open
                        vim.g.undotree_DiffpanelHeight = 10
                    end,
                },

                ---------------------------------------------------------------------------
                -- Outline / symbol navigator (replaces tagbar)
                -- Shows a tree of symbols (functions, classes, variables) for the current
                -- file. Treesitter-only backends — no LSP server required. Works for most
                -- languages with treesitter parsers (treesitter-markdown included).
                -- ~/.vimrc:68,266  tagbar → aerial; now on <F9>
                -- https://github.com/stevearc/aerial.nvim
                -- :help aerial.nvim :help :AerialToggle
                ---------------------------------------------------------------------------
                {
                    "stevearc/aerial.nvim",
                    keys = {
                        { "<F9>", "<cmd>AerialToggle<cr>", desc = "Toggle outline" },
                    },
                    config = function()
                        require("aerial").setup({
                            layout = { min_width = 30 },
                            -- Treesitter backends only (no LSP needed)
                            backends = { "treesitter", "markdown" },
                        })
                    end,
                },

                ---------------------------------------------------------------------------
                -- Git signs
                -- Shows git diff markers in the sign column: added, changed, deleted lines.
                -- Uses thin vertical bars (│) for add/change (less visual noise than blocks),
                -- underscore for deleted, overline for top-delete. Polls git every 1s.
                -- https://github.com/lewis6991/gitsigns.nvim
                -- :help gitsigns.nvim
                ---------------------------------------------------------------------------
                {
                    "lewis6991/gitsigns.nvim",
                    event = { "BufReadPost", "BufNewFile" },
                    config = function()
                        require("gitsigns").setup({
                            signs = {
                                add = { text = "│" },
                                change = { text = "│" },
                                delete = { text = "_" },
                                topdelete = { text = "‾" },
                                changedelete = { text = "~" },
                            },
                            numhl = false,
                            linehl = false,
                            watch_gitdir = { interval = 1000 },
                            sign_priority = 6,
                            update_debounce = 200,
                            current_line_blame = true,       -- show blame in virtual text
                            current_line_blame_opts = {
                                virt_text = true,
                                virt_text_pos = "eol",
                                delay = 500,
                            },
                            on_attach = function(bufnr)
                                local gs = package.loaded.gitsigns
                                local map = function(mode, lhs, rhs, desc)
                                    vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
                                end

                                -- Navigation
                                map("n", "]c", function()
                                    if vim.wo.diff then return "]c" end
                                    vim.schedule(function() gs.next_hunk() end)
                                    return "<Ignore>"
                                end, "Next hunk")
                                map("n", "[c", function()
                                    if vim.wo.diff then return "[c" end
                                    vim.schedule(function() gs.prev_hunk() end)
                                    return "<Ignore>"
                                end, "Prev hunk")

                                -- Actions
                                map("n", "<leader>hs", gs.stage_hunk, "Stage hunk")
                                map("n", "<leader>hr", gs.reset_hunk, "Reset hunk")
                                map("v", "<leader>hs", function() gs.stage_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "Stage hunk")
                                map("v", "<leader>hr", function() gs.reset_hunk({ vim.fn.line("."), vim.fn.line("v") }) end, "Reset hunk")
                                map("n", "<leader>hp", gs.preview_hunk, "Preview hunk diff")
                                map("n", "<leader>hb", gs.blame_line, "Blame line")
                                map("n", "<leader>hd", gs.diffthis, "Diff this file")
                                map("n", "<leader>hD", function() gs.diffthis("~") end, "Diff against HEAD")
                            end,
                        })
                    end,
                },

                ---------------------------------------------------------------------------
                -- Vim-plugins (no Lua wrappers needed)
                -- Classic Vim plugins — tpope's collection for git, text objects, and file ops.
                -- fugitive    — Git porcelain (:Git, :Gdiff, :Gblame, :Glog)  ~/.vimrc:81
                -- gv.vim      — Commit browser (:GV opens log, :GV! is current file)  ~/.vimrc:82
                -- surround    — cs/ds/ys to change/delete/add surroundings (quotes, brackets)  ~/.vimrc:84
                -- unimpaired  — Bracket-pair mappings ([a, ]b, yo, etc.) — loaded at startup  ~/.vimrc:85
                -- abolish     -- :S / :Subvert for variant-preserving substitution  ~/.vimrc:76
                -- eunuch      -- :Remove, :Rename, :Chmod, :Mkdir, :SudoWrite  ~/.vimrc:77
                -- :help fugitive  https://github.com/tpope/vim-fugitive
                -- :help gv.vim    https://github.com/junegunn/gv.vim
                -- :help surround  https://github.com/tpope/vim-surround
                -- :help unimpaired https://github.com/tpope/vim-unimpaired
                -- :help abolish   https://github.com/tpope/vim-abolish
                -- :help eunuch    https://github.com/tpope/vim-eunuch
                ---------------------------------------------------------------------------
                { "tpope/vim-fugitive",     cmd = { "Git", "G", "Gdiff", "Gblame", "Glog", "Gread", "Gwrite" } },
                { "junegunn/gv.vim",        cmd = { "GV" } }, -- :GV opens commit browser, GV! is same command with bang
                { "tpope/vim-surround",     keys = { "cs", "ds", "ys" } },
                { "tpope/vim-unimpaired",   lazy = false }, -- []/][/yo/etc must be ready at startup
                { "tpope/vim-abolish",      cmd = { "Subvert", "S", "Abolish" } },
                { "tpope/vim-eunuch",       cmd = { "Remove", "Rename", "Chmod", "Mkdir", "SudoWrite", "SudoEdit" } },

                ---------------------------------------------------------------------------
                -- lazygit.nvim — visual Git TUI inside Neovim
                -- Opens lazygit in a floating terminal window. Great for interactive
                -- staging, branch management, rebase, stash, and commit history graph.
                -- Requires lazygit CLI (installed separately).
                -- https://github.com/kdheepak/lazygit.nvim
                -- :help lazygit.nvim  https://github.com/jesseduffield/lazygit
                ---------------------------------------------------------------------------
                {
                    "kdheepak/lazygit.nvim",
                    cmd = "LazyGit",
                    keys = {
                        { "<leader>L", "<cmd>LazyGit<cr>", desc = "Open lazygit" },
                    },
                },

                ---------------------------------------------------------------------------
                -- diffview.nvim — side-by-side diff viewer
                -- Opens a tab with file tree and side-by-side diffs. Handles branch
                -- comparisons, file history, and merge conflicts in three-panel layout.
                -- https://github.com/sindrets/diffview.nvim
                -- :help diffview.nvim
                ---------------------------------------------------------------------------
                {
                    "sindrets/diffview.nvim",
                    cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory" },
                    keys = {
                        { "<leader>gd", "<cmd>DiffviewOpen<cr>", desc = "Open diffview" },
                        { "<leader>gD", "<cmd>DiffviewClose<cr>", desc = "Close diffview" },
                        { "<leader>gh", "<cmd>DiffviewFileHistory<cr>", desc = "File history" },
                    },
                },

                ---------------------------------------------------------------------------
                -- Tmux integration
                -- Seamless pane navigation between Neovim windows and tmux panes with the
                -- same keys (<leader>hjkl). vim-tmux-navigator intercepts edge-crossing
                -- commands and forwards them to tmux. lazy=false ensures it's available
                -- at startup (needed for every Normal-mode session).
                -- https://github.com/christoomey/vim-tmux-navigator
                -- :help vim-tmux-navigator
                ---------------------------------------------------------------------------
                {
                    "christoomey/vim-tmux-navigator",
                    lazy = false,
                    init = function()
                        vim.g.tmux_navigator_no_mappings = 1
                    end,
                },

                ---------------------------------------------------------------------------
                -- Quick-scope: highlight f/t/F/T targets
                -- When you press f, F, t, or T, Quick-scope highlights the target character(s)
                -- in the current line making it easier to aim your motion.
                -- Config: only highlight for f/F commands (not t/T or other keys by default).
                -- https://github.com/unblevable/quick-scope
                -- :help quick-scope
                ---------------------------------------------------------------------------
                {
                    "unblevable/quick-scope",
                    init = function()
                        vim.g.qs_highlight_on_keys = { "f", "F" }
                    end,
                },

                ---------------------------------------------------------------------------
                -- Bookmarks
                -- File-scoped bookmarks with persistent storage (survives Neovim restarts).
                -- Uses ♥ as the sign, orange on dark backgrounds. Bookmarks are stored in
                -- vim_data/vim/bookmarks (shared with Vim for cross-editor portability).
                -- Default key mappings disabled (use mm / mb / mc from vim-bookmarks).
                -- https://github.com/MattesGroeger/vim-bookmarks
                -- :help vim-bookmarks
                ---------------------------------------------------------------------------
                {
                    "MattesGroeger/vim-bookmarks",
                    lazy = false,
                    init = function()
                        vim.g.bookmark_sign = "♥"
                        vim.g.bookmark_no_default_key_mappings = 1
                        vim.g.bookmark_auto_save_file = vim_data .. "/vim/bookmarks"
                        -- Highlight so the sign is visible on dark gruvbox
                        vim.cmd([[
                        highlight BookmarkSign ctermbg=NONE ctermfg=160 guibg=NONE guifg=#fe8019
                        highlight BookmarkAnnotationSign ctermbg=NONE ctermfg=160 guibg=NONE guifg=#fe8019
                        ]])
                    end,
                    config = function()
                        -- Same mappings as in .vimrc — all use <leader>m prefix
                        vim.keymap.set("n", "<leader>mm", "<Plug>BookmarkToggle",             { desc = "Toggle bookmark" })
                        vim.keymap.set("n", "<leader>mi", "<Plug>BookmarkAnnotate",           { desc = "Annotate bookmark" })
                        vim.keymap.set("n", "<leader>mn", "<Plug>BookmarkNext",               { desc = "Next bookmark" })
                        vim.keymap.set("n", "<leader>mp", "<Plug>BookmarkPrev",               { desc = "Previous bookmark" })
                        vim.keymap.set("n", "<leader>ma", "<Plug>BookmarkShowAll",            { desc = "Show all bookmarks" })
                        vim.keymap.set("n", "<leader>mc", "<Plug>BookmarkClear",              { desc = "Clear bookmark" })
                        vim.keymap.set("n", "<leader>mx", "<Plug>BookmarkClearAll",           { desc = "Clear all bookmarks" })
                        vim.keymap.set("n", "<leader>mkk", "<Plug>BookmarkMoveUp",            { desc = "Move bookmark up" })
                        vim.keymap.set("n", "<leader>mjj", "<Plug>BookmarkMoveDown",          { desc = "Move bookmark down" })
                        vim.keymap.set("n", "<leader>mg", "<Plug>BookmarkMoveToLine",         { desc = "Move bookmark to line" })
                    end,
                },

                ---------------------------------------------------------------------------
                -- vCoolor — color picker
                -- Opens a visual color wheel to pick and insert hex/rgb colors.
                -- Triggered via <localleader>c (localleader is Space → <Space>c).
                -- https://github.com/KabbAmine/vCoolor.vim
                ---------------------------------------------------------------------------
                {
                    "KabbAmine/vCoolor.vim",
                    keys = {
                        { "<localleader>c", "<cmd>VCoolor<cr>", desc = "Open color picker" },
                    },
                },

                ---------------------------------------------------------------------------
                -- Color highlighter (replaces lilydjwg/colorizer)
                -- Highlights hex/rgb/hsl color codes in buffers with their actual color.
                -- Works on all filetypes. names=false disables CSS named color highlighting
                -- (avoids false positives in code where "red", "blue" are variable names).
                -- https://github.com/NvChad/nvim-colorizer.lua
                -- :help nvim-colorizer.lua
                ---------------------------------------------------------------------------
                {
                    "NvChad/nvim-colorizer.lua",
                    event = "VeryLazy",
                    config = function()
                        require("colorizer").setup({
                            filetypes = { "*" },
                            user_default_options = { names = false },
                        })
                    end,
                },

                ---------------------------------------------------------------------------
                -- Mason — LSP server installer
                -- Installs and manages LSP servers, linters, formatters.
                -- :Mason opens the installer UI, :MasonUpdate refreshes the registry.
                -- https://github.com/williamboman/mason.nvim
                -- :help mason
                ---------------------------------------------------------------------------
                {
                    "williamboman/mason.nvim",
                    build = ":MasonUpdate",
                    config = function()
                        require("mason").setup()
                    end,
                },

                ---------------------------------------------------------------------------
                -- mason-lspconfig — bridge between Mason and lspconfig
                -- Auto-installs selected servers and sets up lspconfig for each one.
                -- https://github.com/williamboman/mason-lspconfig.nvim
                -- :help mason-lspconfig
                ---------------------------------------------------------------------------
                {
                    "williamboman/mason-lspconfig.nvim",
                    dependencies = { "mason.nvim", "neovim/nvim-lspconfig" },
                    config = function()
                        require("mason-lspconfig").setup({
                            ensure_installed = {
                                "lua_ls",    -- Lua (lazy.nvim, Neovim config)
                                "yamlls",    -- YAML (GitHub Actions, Docker Compose)
                                "jsonls",    -- JSON (package.json, tsconfig)
                                "bashls",    -- Bash
                                "marksman",  -- Markdown
                                "vimls",     -- VimL
                            },
                            handlers = {
                                -- Default handler: set up each server with blink.cmp capabilities
                                function(server_name)
                                    local opts = {}
                                    local ok, blink = pcall(require, "blink.cmp")
                                    if ok then
                                        opts.capabilities = blink.get_lsp_capabilities(
                                            vim.lsp.protocol.make_client_capabilities()
                                        )
                                    end
                                    require("lspconfig")[server_name].setup(opts)
                                end,
                            },
                        })
                    end,
                },

                ---------------------------------------------------------------------------
                -- intellij-lsp.nvim — JetBrains IntelliJ LSP server for Java/Kotlin
                -- Replaces jdtls. Downloads intellij-server bundle on first start.
                -- Requires EULA acceptance (30-day trial, then IntelliJ IDEA Ultimate license).
                -- https://github.com/JetBrains/intellij-lsp.nvim
                ---------------------------------------------------------------------------
                {
                    'JetBrains/intellij-lsp.nvim',
                    dependencies = { 'mfussenegger/nvim-dap' },
                    ---@module 'intellij-lsp'
                    ---@type IntellijLspConfig
                    opts = {
                        completion = false,
                        build_tool = 'maven',
                        decompiler = true,
                        run = true,
                        test = true,
                        debug = true,
                        keymaps = { prefix = '<localleader>' },
                    },
                },

                ---------------------------------------------------------------------------
                -- nvim-lspconfig — LSP client configuration
                -- Configures LSP keymaps and capabilities for completion via blink.cmp.
                -- Servers are managed by Mason + mason-lspconfig (auto-installs above).
                -- https://github.com/neovim/nvim-lspconfig
                -- :help lspconfig :help lsp
                ---------------------------------------------------------------------------
                {
                    "neovim/nvim-lspconfig",
                    dependencies = { "mason.nvim" },
                    config = function()
                        -- LSP keymaps (set per-buffer on LspAttach)
                        vim.api.nvim_create_autocmd("LspAttach", {
                            group = vim.api.nvim_create_augroup("lsp_config", { clear = true }),
                            callback = function(args)
                                local buf = args.buf
                                local map = function(mode, lhs, rhs, desc)
                                    vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc })
                                end

                                map("n", "gd", vim.lsp.buf.definition, "Go to definition")
                                map("n", "gr", vim.lsp.buf.references, "References")
                                map("n", "K", vim.lsp.buf.hover, "Hover documentation")
                                map("n", "<leader>rn", vim.lsp.buf.rename, "Rename symbol")
                                map({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, "Code action")
                                map("n", "[d", vim.diagnostic.goto_prev, "Previous diagnostic")
                                map("n", "]d", vim.diagnostic.goto_next, "Next diagnostic")
                                map("n", "<leader>e", vim.diagnostic.open_float, "Show diagnostic")
                            end,
                        })

                    end,
                },

                ---------------------------------------------------------------------------
                -- blink.cmp — completion engine
                -- Rust-based completion with LSP, buffer, path, and snippet sources.
                -- Replaces nvim-cmp — faster, fewer dependencies, built-in snippet support.
                -- https://github.com/Saghen/blink.cmp
                -- :help blink.cmp
                ---------------------------------------------------------------------------
                {
                    "saghen/blink.cmp",
                    dependencies = {
                        "rafamadriz/friendly-snippets",
                        "L3MON4D3/LuaSnip", -- snippet engine for luasnip preset
                    },
                    version = "*",
                    event = "InsertEnter",
                    config = function()
                        require("blink.cmp").setup({
                            keymap = {
                                preset = "default",
                                ["<C-space>"] = { "show", "hide" },
                            },
                            completion = {
                                documentation = { auto_show = true },
                                ghost_text = { enabled = true },
                            },
                            sources = {
                                default = { "lsp", "path", "snippets", "buffer" },
                            },
                            snippets = {
                                preset = "luasnip",
                            },
                        })
                    end,
                },

                ---------------------------------------------------------------------------
                -- Formatter (auto-format on save)
                -- Formats the buffer on :w using per-filetype formatters.
                -- Requires formatter CLIs: stylua, jq, yamlfmt, prettier, shfmt, sqlfmt.
                -- https://github.com/stevearc/conform.nvim
                ---------------------------------------------------------------------------
                {
                    "stevearc/conform.nvim",
                    event = "BufWritePre",
                    config = function()
                        require("conform").setup({
                            formatters_by_ft = {
                                lua = { "stylua" },
                                json = { "jq" },
                                yaml = { "yamlfmt" },
                                markdown = { "prettier" },
                                sh = { "shfmt" },
                                sql = { "sqlfmt" },
                            },
                            format_on_save = { timeout_ms = 500 },
                        })
                    end,
                },

                ---------------------------------------------------------------------------
                -- Diagnostics list
                -- Shows all LSP diagnostics in a filterable list. <leader>xx for project,
                -- <leader>xw for current buffer. Navigate with j/k, Enter jumps to location.
                -- https://github.com/folke/trouble.nvim
                ---------------------------------------------------------------------------
                {
                    "folke/trouble.nvim",
                    keys = {
                        { "<leader>xx", "<cmd>Trouble diagnostics toggle<cr>", desc = "Diagnostics (all)" },
                        { "<leader>xw", "<cmd>Trouble diagnostics toggle filter.buf=0<cr>", desc = "Diagnostics (buffer)" },
                    },
                },

                ---------------------------------------------------------------------------
                -- which-key — show available keymaps after pressing <leader>
                -- Displays a popup with all <leader>X mappings and their descriptions.
                -- https://github.com/folke/which-key.nvim
                -- :help which-key
                ---------------------------------------------------------------------------
                {
                    "folke/which-key.nvim",
                    event = "VeryLazy",
                    config = function()
                        require("which-key").setup({
                            preset = "helix",
                            delay = vim.o.timeoutlen,
                        })
                    end,
                },

                ---------------------------------------------------------------------------
                -- Auto-toggle relative numbers
                -- Switches to absolute numbers in insert mode, back to relative in normal.
                -- Small quality-of-life: relnumber is useless while typing.
                -- https://github.com/sitiom/nvim-numbertoggle
                ---------------------------------------------------------------------------
                {
                    "sitiom/nvim-numbertoggle",
                    lazy = false,
                },
            }
