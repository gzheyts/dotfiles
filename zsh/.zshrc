# Path to your oh-my-zsh installation.
export ZSH=$HOME/.oh-my-zsh
ZSH_CUSTOM=$HOME/.zsh-custom
eval `dircolors ~/.dircolors/dircolors.mine`

ENABLE_CORRECTION="true"

# ZSHZ setings
export ZSHZ_CASE=smart

plugins=(
    command-not-found
    zsh-autosuggestions
    cp
    docker
    docker-compose
    extract
    git
    httpie
    jump
    last-working-dir
    mvn
    rsync
    systemd
    vi-mode
    vundle
    colored-man-pages
    compleat
    fzf
    gitignore
    grc
    history
    kubectl
    minikube
    sdk
    snap
    taskwarrior
    timer
    tmuxinator
    ubuntu
    web-search
    zoxide
)

# Skip compaudit (security audit of all fpath dirs) on every startup —
# omz runs compinit without -C, this avoids ~30ms per launch.
ZSH_COMPFIX=true

source $ZSH/oh-my-zsh.sh

# You may need to manually set your language environment
# export LANG=en_US.UTF-8

# Preferred editor for local and remote sessions
export EDITOR='nvim'
export VISUAL='nvim'

export PATH="$PATH:$HOME/.bin:$HOME/.local/bin"

setopt no_nomatch
