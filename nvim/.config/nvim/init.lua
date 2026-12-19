-- init.lua — Neovim bootstrap (entry point)
--
-- Bootstrap flow:
--   1. Set leader keys (, and space) — must come before anything else
--   2. Auto-install lazy.nvim if missing (git clone to stdpath("data"))
--   3. Load core config modules: options → keymaps → autocmds
--   4. Start lazy.nvim with plugin specs from lua/plugins/
--
-- :help vim.g.mapleader :help vim.g.maplocalleader
-- :help vim.fn.stdpath() :help vim.loop
-- :help :runtimepath :help vim.opt.rtp:prepend()
-- :help lazy.nvim: https://github.com/folke/lazy.nvim

-- Leader keys  {{{1
-- , is the leader for most custom mappings (overrides Vim's default , repeat).
-- Space is localleader (used by some plugin mappings).
-- These must be set before any keymaps or plugin configs reference them.
-- :help vim.g.mapleader :help vim.g.maplocalleader
vim.g.mapleader = ","
vim.g.maplocalleader = " "

-- lazy.nvim bootstrap  {{{1
-- Clone lazy.nvim into stdpath("data")/lazy/lazy.nvim if not present.
-- --filter=blob:none fetches only the latest commit (minimal download).
-- rtp:prepend() adds the lazy directory to the runtimepath so
-- require("lazy") resolves correctly.
-- :help vim.fn.stdpath() :help vim.loop
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
    vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git",
        "--branch=stable",
        lazypath,
    })
end
vim.opt.rtp:prepend(lazypath)

-- Core config  {{{1
-- Loaded before plugins so options/keymaps/autocmds are in effect
-- when plugins reference them. require() resolves to lua/config/<name>
-- (lua/ is in the Neovim runtimepath by default).
-- :help require() (Lua module resolution)
require("config.options")
require("config.keymaps")
require("config.autocmds")

-- Plugins  {{{1
-- Hand the plugin specs (return value of lua/plugins/init.lua) to
-- lazy.nvim. lazy.nvim handles lazy-loading, config, and updates.
-- :help lazy.nvim :help require("lazy").setup()
require("lazy").setup(require("plugins"))
