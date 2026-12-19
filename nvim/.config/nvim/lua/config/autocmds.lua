-- config/autocmds.lua — filetype and event autocmds from ~/.vimrc
-- Each block explains the rationale; matching vimrc lines are annotated.
-- :help vim.api.nvim_create_autocmd() :help vim.filetype.add()
-- :help FileType :help BufWinEnter

local autocmd = vim.api.nvim_create_autocmd

-- ─── Filetype overrides ─────────────────────────────────────────
-- Register .mdc as markdown so they get treesitter + render-markdown.
-- .notes under ~/Yandex.Disk/notes/ is handled by vimwiki (global_ext=0),
-- but .notes elsewhere still need markdown filetype for reasonable syntax.
-- .mdc   → ~/.vimrc:241  (BufRead,BufNewFile *.mdc setfiletype markdown)
-- .notes → ~/.vimrc:231  (vimwiki owns ~/Yandex.Disk/notes/*.notes)
-- :help vim.filetype.add()
vim.filetype.add({
    extension = {
        notes = "markdown",
        mdc   = "markdown",
    },
})

-- YAML: 2-space indent, fold at level 20
-- YAML conventionally uses 2-space indentation. foldlevelstart=20 keeps
-- folds open up to depth 20 at startup — YAML rarely nests deeper.
-- ~/.vimrc:139-143
-- :help FileType :help foldlevelstart
autocmd("FileType", {
    pattern = "yaml",
    command = "setlocal ts=2 sts=2 sw=2 expandtab foldlevelstart=20",
})

-- Markdown / vimwiki: manual folds
-- Treesitter folds for markdown are inconsistent. Manual folds (zf)
-- let you collapse sections ad-hoc as you read.
-- ~/.vimrc:234-237
-- :help 'foldmethod'
autocmd("FileType", {
    pattern = { "markdown", "vimwiki" },
    command = "setlocal foldmethod=manual",
})

-- SQL / PLSQL: tabs (not spaces), width 2, no smarttab
-- SQL code is typically tab-indented. 2-space tab width matches common
-- SQL style (SELECT, FROM, JOIN alignment). smarttab off so Tab always
-- inserts tabstop even in mid-line.
-- ~/.vimrc:196-199
-- :help 'expandtab' :help 'tabstop' :help 'smarttab' :help vim.bo
autocmd("FileType", {
    pattern = { "sql", "plsql" },
    callback = function()
        vim.bo.expandtab = false
        vim.bo.tabstop = 2
        vim.bo.shiftwidth = 2
        vim.bo.softtabstop = 2
        vim.bo.smarttab = false
    end,
})

-- Help buffers: clean display
-- Hide unnecessary UI elements: statusline (lualine is redundant),
-- invisible chars (list), and spellcheck for help windows.
-- ~/.vimrc:149-153
-- :help 'laststatus' :help 'list' :help 'spell'
autocmd("FileType", {
    pattern = "help",
    command = "setlocal laststatus=0 nolist nospell",
})

-- :help BufWinEnter :help :wincmd
-- Move help window to the rightmost vertical split.
-- wincmd L moves the current window to the right edge of the editor layout.
-- New (vimrc didn't position help windows; cleaner layout)
autocmd("BufWinEnter", {
    pattern = "help",
    command = "wincmd L",
})
