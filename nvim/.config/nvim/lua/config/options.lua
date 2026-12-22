-- config/options.lua — vim options ported from ~/.vimrc
-- Each option that matches vimrc is annotated with its source line.
-- Only values that differ from nvim defaults or are explicit in vimrc.
-- Each section explains the rationale; each option has a one-liner.
-- For full docs: :help '<option>'

-- UI  {{{1
-- Numbers: absolute on current line, relative everywhere else (for motion
-- counts: 5j, d7k). cursorline highlights the active row. signcolumn always
-- on prevents layout shift when git/diagnostic signs appear.
-- showmode is handled by lualine (cleaner display).
-- mouse=a enables all mouse interactions (resize, selection, tabs).
-- :help 'number' :help 'relativenumber' :help 'cursorline'
-- :help 'showmode' :help 'signcolumn' :help 'mouse'
vim.opt.mouse = "a"                          -- ~/.vimrc:161  Enable mouse for all modes
vim.opt.number = true                       -- ~/.vimrc:164  Show absolute line number for current line
vim.opt.relativenumber = true               -- ~/.vimrc:165  Show distance from cursor for other lines
vim.opt.numberwidth = 4                     -- ~/.vimrc:167  Minimum gutter width
vim.opt.cursorline = false                   -- new           Disabled (user preference)
vim.opt.showmode = false                    -- ~/.vimrc:174  lualine shows the mode
vim.opt.signcolumn = "yes"                  -- new           Always-on prevents gutter shift

-- Wildmenu  {{{1
-- Tab-completion for Ex commands — shows all matches in a popup.
-- list:full means Tab shows all matches, Shift-Tab cycles backward.
-- :help 'wildmenu' :help 'wildmode'
vim.opt.wildmenu = true                     -- ~/.vimrc:162  Enhanced command-line completion
vim.opt.wildmode = "list:full"              -- ~/.vimrc:163  Show all matches in a list

-- Search  {{{1
-- Case-insensitive by default (ignorecase); smartcase switches to
-- case-sensitive when you type an uppercase letter. incsearch jumps
-- to matches as you type (no Enter needed for preview).
-- :help 'ignorecase' :help 'smartcase' :help 'incsearch'
vim.opt.ignorecase = true                   -- ~/.vimrc:169  Case-insensitive search
vim.opt.smartcase = true                    -- ~/.vimrc:170  Upper → case-sensitive; lower → case-insensitive
vim.opt.incsearch = true                    -- ~/.vimrc:171  Show matches while typing

-- Indent  {{{1
-- 4-space soft tabs: expandtab inserts spaces, autoindent preserves indent
-- level. Tab always inserts 4 spaces (tabstop = shiftwidth = softtabstop = 4).
-- smarttab: Tab at line start → shiftwidth, after text → tabstop.
-- :help 'autoindent' :help 'expandtab' :help 'tabstop'
-- :help 'shiftwidth' :help 'softtabstop' :help 'smarttab'
vim.opt.autoindent = true                   -- ~/.vimrc:160  Preserve indent level on new line
vim.opt.expandtab = true                    -- ~/.vimrc:190  Tab inserts spaces (soft tabs)
vim.opt.tabstop = 4                         -- ~/.vimrc:191  Visual width of a tab character
vim.opt.softtabstop = 4                     -- ~/.vimrc:192  Tab key inserts N spaces
vim.opt.shiftwidth = 4                      -- ~/.vimrc:193  >> / << / autoindent step size
vim.opt.smarttab = true                     -- ~/.vimrc:194  Tab at line start → shiftwidth

-- Display  {{{1
-- Visual markers for whitespace (listchars: tab → → , trailing space ⋅, eol ¬).
-- showbreak marks wrapped lines. colorcolumn shows a ruler at 120 columns.
-- Treesitter handles syntax but synmaxcol limits regex highlighting as fallback.
-- :help 'listchars' :help 'showbreak' :help 'scrolljump'
-- :help 'colorcolumn' :help 'synmaxcol'
vim.opt.listchars = "tab:→ ,eol:¬,trail:⋅,extends:❯,precedes:❮" -- ~/.vimrc:179  Whitespace markers
vim.opt.showbreak = "↪"                     -- ~/.vimrc:202  Wrap indicator on continued lines
vim.opt.scrolljump = 5                      -- ~/.vimrc:203  Min lines to scroll when cursor moves off-screen
vim.opt.colorcolumn = "120"                 -- ~/.vimrc:207  Visual ruler at column 120
vim.opt.synmaxcol = 120                     -- ~/.vimrc:206  Regex sync limit (treesitter ignores this)

-- Behavior  {{{1
-- hidden lets modified buffers stay open when switching away (no forced :w).
-- autowrite saves on :make/:next/:grep. updatemtime triggers CursorHold events
-- (used by lualine, gitsigns). timeoutlen controls how long to wait for mapped
-- sequences (e.g. ,,leader does not fire on single ,). ttimeoutlen is for
-- terminal escape sequences (50ms is safe for modern terminals).
-- undofile persists undo history across sessions.
-- :help 'hidden' :help 'autowrite' :help 'updatetime'
-- :help 'timeout' :help 'ttimeout' :help 'ttimeoutlen'
-- :help 'foldmethod' :help 'undofile'
vim.opt.hidden = true                       -- ~/.vimrc:204  Keep modified buffers in background
vim.opt.autowrite = true                    -- ~/.vimrc:168  Auto-save on :make/:next/:grep
vim.opt.updatetime = 300                    -- ~/.vimrc:173  CursorHold interval (ms)
vim.opt.timeout = true                      -- ~/.vimrc:175  Wait for mapped key sequences
vim.opt.ttimeout = true                     -- ~/.vimrc:175  Wait for terminal key codes
vim.opt.ttimeoutlen = 50                    -- ~/.vimrc:176  Terminal escape sequence timeout (ms)
vim.opt.scrolloff = 5                       -- new           Keep cursor 5 lines from top/bottom edge
vim.opt.sidescrolloff = 5                   -- new           Keep cursor 5 columns from left/right edge
vim.opt.showfulltag = true                  -- ~/.vimrc:177  Full tag details in completion popup
vim.opt.foldmethod = "manual"               -- ~/.vimrc:178  Manual folds only (zf / marker)
vim.opt.undofile = true                     -- ~/.vimrc:334  Persistent undo across sessions

-- Files  {{{1
-- No backup files (git is the history). writebackup off avoids .backup artifacts.
-- shortmess:a shortens messages. "c" removes the "match x of y" in completion.
-- :help 'backup' :help 'writebackup' :help 'shortmess'
vim.opt.backup = false                      -- ~/.vimrc:182  No backup files (git instead)
vim.opt.writebackup = false                 -- ~/.vimrc:183  No .backup temp files on write
vim.opt.shortmess:append("c")               -- ~/.vimrc:186  Shorter completion messages

-- Grep  {{{1
-- Use ripgrep instead of grep — faster, respects .gitignore, supports
-- --smart-case natively. :grep then populates the quickfix list.
-- :help 'grepprg' :help :grep
vim.opt.grepprg = "rg --vimgrep --smart-case"   -- ~/.vimrc:119  Ripgrep as :grep backend

-- Colors  {{{1
-- termguicolors enables true-color (24-bit) output — requires a compatible
-- terminal. background=dark sets the theme variant. NonText/SpecialKey
-- highlights are dimmed to reduce visual noise in the gutter.
-- :help 'termguicolors' :help 'background' :help :highlight
vim.opt.termguicolors = true                -- ~/.vimrc:248  24-bit color in terminal
vim.o.background = "dark"                   -- ~/.vimrc:253  Before colorscheme load
vim.cmd("highlight NonText guifg=#4a4a59")  -- ~/.vimrc:260  Dim non-text chars (eof ~, line wraps)
vim.cmd("highlight SpecialKey guifg=#4a4a59") -- ~/.vimrc:261  Dim special key chars (listchars)
