# ~/.zshenv — the only zsh file in $HOME (zsh reads it before ZDOTDIR exists).
# Sets XDG vars, redirects zsh to $ZDOTDIR, then holds env for ALL shells.
export XDG_CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
export XDG_CACHE_HOME="${XDG_CACHE_HOME:-$HOME/.cache}"
export XDG_DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
export XDG_STATE_HOME="${XDG_STATE_HOME:-$HOME/.local/state}"
export ZDOTDIR="${XDG_CONFIG_HOME}/zsh"
export EDITOR='nvim' VISUAL='nvim'
typeset -U path PATH
path=($path "$HOME/.bin" "$HOME/.local/bin")
export PATH
export HISTFILE="${XDG_STATE_HOME}/zsh/history"
# skip Ubuntu's global compinit in /etc/zsh/zshrc — the pack runs its own
# (exported: nested shells inherit ZDOTDIR and read $ZDOTDIR/.zshenv, not ~/.zshenv)
export skip_global_compinit=1
