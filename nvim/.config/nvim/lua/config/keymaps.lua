-- config/keymaps.lua — all keymaps ported from ~/.vimrc
-- Sections: Clipboard, File, Git/Shell, tmux, FZF, copypath, langmap
-- Each mapping that matches vimrc is annotated with its source line.
-- :help vim.keymap.set() :help map-arguments
-- Leader is , (set in init.lua: vim.g.mapleader = ",")

local map = vim.keymap.set

-- ─── Clipboard ──────────────────────────────────────────────────
-- Yank/paste through system clipboard registers ("+). <leader>y / <leader>p
-- replace the awkward "*y /*p. Works in Normal and Visual modes.
-- :help registers :help "+
map({ "n", "v" }, "<leader>y", '"+y',  { desc = "~/.vimrc:310 Yank to clipboard" })
map({ "n", "v" }, "<leader>Y", '"+Y',  { desc = "~/.vimrc:311 Yank (linewise) to clipboard" })
map({ "n", "v" }, "<leader>p", '"+p',  { desc = "~/.vimrc:312 Paste from clipboard" })
map({ "n", "v" }, "<leader>P", '"+P',  { desc = "~/.vimrc:313 Paste (before) from clipboard" })

-- ─── File ───────────────────────────────────────────────────────
-- :update saves only if modified (safer than :w which resets modified flag);
-- :restart restarts Neovim without shelling out (preserves session).
-- :help :update :help :restart
map("n", "<leader>w",  "<cmd>update<cr>",       { desc = "~/.vimrc:316 Save file (only if modified)" })
map("n", "<leader>ev", "<cmd>lua require('fzf-lua').files({ cwd = vim.fn.stdpath('config') })<cr>", { desc = "~/.vimrc:256 Edit nvim config (fzf-lua vs :vsp $MYVIMRC)" })
map("n", "<leader>sv", "<cmd>restart<cr>",      { desc = "~/.vimrc:257 Restart Neovim (vs :so $MYVIMRC)" })

-- ─── Git / Shell ────────────────────────────────────────────────
-- glow renders the current file as markdown in the terminal (no browser).
-- :copen 30 opens the quickfix list (last :grep/:make output) with 30 lines.
-- :shell drops to an interactive shell; type exit to return to Neovim.
-- Git-specific keymaps: diffview (<leader>gd, <leader>gh) and lazygit
-- (<leader>L opens lazygit, <leader>gd/gh diffview) are defined in plugin specs.
-- :help :copen :help :shell :help :c_window
map("n", "<leader>gv", "<cmd>silent !glow %<cr>", { desc = "~/.vimrc:293 Preview markdown with glow" })
map("n", "<leader>gq", "<cmd>copen 30<cr>",       { desc = "~/.vimrc:291 Open quickfix (30 lines)" })
map("n", "<leader>gs", "<cmd>shell<cr>",           { desc = "~/.vimrc:292 Open interactive shell" })

-- ─── Gitsigns hunk operations ───────────────────────────────────
-- Set per-buffer in gitsigns on_attach. ]c/[c navigate hunks (falls
-- back to Vim diff-mode ]c when :diffthis is active).
-- New (replaces vimrc's vim-gitgutter which lacked keymaps)
-- :help gitsigns :help gitsigns-usage
-- ]c  → next hunk          [c  → prev hunk
-- <leader>hs → stage hunk  <leader>hr → reset hunk
-- <leader>hp → preview     <leader>hb → blame line
-- <leader>hd → diff file   <leader>hD → diff against HEAD

-- ─── tmux-navigator ─────────────────────────────────────────────
-- Navigate tmux panes with <leader>hjkl instead of <prefix>+arrow. When at
-- Neovim's window edge, the command passes through to the adjacent tmux pane.
-- vim-tmux-navigator plugin handles the passthrough (loaded with lazy=false).
-- :help vim-tmux-navigator
map("n", "<leader>h",  "<cmd>TmuxNavigateLeft<cr>",  { nowait = true, desc = "~/.vimrc:269 Navigate tmux pane left" })
map("n", "<leader>j",  "<cmd>TmuxNavigateDown<cr>",  { nowait = true, desc = "~/.vimrc:270 Navigate tmux pane down" })
map("n", "<leader>k",  "<cmd>TmuxNavigateUp<cr>",    { nowait = true, desc = "~/.vimrc:271 Navigate tmux pane up" })
map("n", "<leader>l",  "<cmd>TmuxNavigateRight<cr>", { nowait = true, desc = "~/.vimrc:272 Navigate tmux pane right" })
map("n", "<leader>\\", "<cmd>TmuxNavigatePrevious<cr>", { nowait = true, desc = "~/.vimrc:274 Previous tmux pane" })

-- ─── F-key function mappings — defined in plugin specs for lazy-loading ─
-- <F4>/<M-1>  NERDTree toggle
-- <F5>      Undotree toggle
-- <F9>      Aerial outline/symbols toggle
-- ~/.vimrc:263,266  (F4 NERDTree, F8 tagbar → now F9 aerial)

-- ─── Copypath (replaces copypath.vim) ───────────────────────────
-- Copies the full absolute path of the current file to system clipboard.
-- Pure Lua — no plugin needed. Shows a notification on success.
-- vim.fn.expand("%:p") returns the absolute path of the current buffer.
-- New (replaces vim-scripts/copypath.vim which had no keymap in vimrc)
-- :help vim.fn.expand() :help expand() :help vim.fn.setreg() :help vim.notify()
map("n", "<leader>cp", function()
    local path = vim.fn.expand("%:p")
    vim.fn.setreg("+", path)
    vim.notify("Copied: " .. path)
end, { desc = "Copy full path to clipboard" })

-- ─── FZF-Lua (keys defined in plugin spec for lazy-load trigger) ──
-- Keymaps like <C-p>, <leader>ff, <leader>fb, etc. are defined inside
-- the fzf-lua plugin spec in plugins/init.lua so lazy.nvim can lazy-load
-- fzf-lua on first use. Maps defined here would load fzf-lua at startup.
-- ~/.vimrc:277-303 Replaces fzf.vim with fzf-lua (same keybindings)

-- ─── Bookmark mappings (defined in vim-bookmarks plugin spec) ─────
-- Set in plugins/init.lua (lazy=false, config block) as they use <Plug>
-- mappings from vim-bookmarks. Documented here for discoverability.
-- ~/.vimrc:217-226  <leader>mm → toggle        <leader>mi → annotate
-- <leader>mn → next           <leader>mp → prev
-- <leader>ma → show all       <leader>mc → clear
-- <leader>mx → clear all      <leader>mkk → move up
-- <leader>mjj → move down     <leader>mg → move to line

-- ─── vCoolor color picker (defined in vCoolor plugin spec) ───────
-- <localleader>c → <Space>c → opens color wheel to insert hex/rgb.
-- ~/.vimrc:307

-- ─── LSP keymaps ─────────────────────────────────────────────────
-- These are set per-buffer in the LspAttach autocmd (plugins/init.lua,
-- lspconfig config). Documented here so all keymaps are visible in one
-- place; the actual map() calls are in the plugin spec because they
-- depend on LSP client events.
-- gd  → vim.lsp.buf.definition      — jump to definition
-- gr  → vim.lsp.buf.references      — list references
-- K   → vim.lsp.buf.hover           — ~/.vimrc:357 hover documentation
-- rn  → vim.lsp.buf.rename          — rename symbol
-- ca  → vim.lsp.buf.code_action     — apply code action
-- ]d  → vim.diagnostic.goto_next    — next diagnostic (~/.vimrc:371 [g → ]d)
-- [d  → vim.diagnostic.goto_prev    — previous diagnostic
-- <leader>e → vim.diagnostic.open_float — show diagnostic under cursor

-- ─── Russian langmap ────────────────────────────────────────────
-- Maps Russian keyboard layout to English keys for Normal mode commands.
-- When the system layout is Russian, pressing й (where j usually is)
-- acts as j (down motion). Insert mode is NOT affected — typing Russian
-- text inserts Cyrillic characters directly (vim bypasses langmap for
-- actual insert). Uses Neovim's native langmap. ~/.vimrc:376-441 uses
-- explicit noremap instead (vim doesn't have langmap).
-- :help 'langmap'
vim.o.langmap = "ё;`,й;q,ц;w,у;e,к;r,е;t,н;y,г;u,ш;i,щ;o,з;p,х;[,ъ;],ф;a,ы;s,в;d,а;f,п;g,р;h,о;j,л;k,д;l,ж;:,э;\",я;z,ч;x,с;c,м;v,и;b,т;n,ь;m,б;\\,,ю;.,Ё;~,Й;Q,Ц;W,У;E,К;R,Е;T,Н;Y,Г;U,Ш;I,Щ;O,З;P,Х;{,Ъ;},Ф;A,Ы;S,В;D,А;F,П;G,Р;H,О;J,Л;K,Д;L,Ж;:,Э;\",Я;Z,Ч;X,С;C,М;V,И;B,Т;N,Ь;M,Б;\\<,Ю;\\>"

-- ─── netrw disable ──────────────────────────────────────────────
-- NERDTree replaces netrw as the file explorer. Disabling netrw
-- prevents it from handling directory listings when opening a folder.
-- New (vimrc didn't disable netrw; NERDTree-tabs coexisted)
-- :help netrw :help loading-plugin
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
