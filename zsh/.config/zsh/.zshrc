# ============================================================================
# zsh config — native (no oh-my-zsh, no vendored omz code)
# Layout: $ZDOTDIR/{aliases,config,completions,functions,prompts}
# Load order (matters):
#   env(.zshenv) -> cache/compinit -> options -> completion zstyles
#   -> key-bindings -> helpers(functions/*.zsh) -> fzf/zoxide -> bootstrap
#   -> prompt -> zsh-autosuggestions + zsh-syntax-highlighting (LAST)
# ============================================================================

# --- pack root: $ZDOTDIR (XDG); fallback for direct source ---
ZSH_PACK="${ZDOTDIR:-$HOME/.config/zsh}"
setopt no_nomatch

# --- cache dir + completion dump ---
ZSH_CACHE_DIR="${XDG_CACHE_HOME:-$HOME/.cache}/zsh"
export ZSH_CACHE_DIR
command mkdir -p "$ZSH_CACHE_DIR/completions"
SHORT_HOST="${HOST/.*/}"
ZSH_COMPDUMP="${XDG_CACHE_HOME:-$HOME/.cache}/zsh/zcompdump-${SHORT_HOST}-${ZSH_VERSION}"
export ZSH_COMPDUMP

# --- correction (read below in options section) ---
ENABLE_CORRECTION="true"

# --- dircolors / LS_COLORS ---
eval "$(dircolors ~/.dircolors/dircolors.mine)"

# --- fpath: completions + functions (autoload) ---
fpath=(
  $ZSH_PACK/completions
  $ZSH_PACK/functions
  $ZSH_PACK/prompts
  $fpath
)

# --- completion system (-C skips compaudit scan) ---
autoload -Uz compinit
compinit -C -d "$ZSH_COMPDUMP"

# --- core options (native; replaces omz lib/{directories,misc,correction}.zsh) ---
setopt auto_cd auto_pushd pushd_ignore_dups pushdminus
setopt multios long_list_jobs interactivecomments
setopt prompt_subst

if [[ "$ENABLE_CORRECTION" == "true" ]]; then
  alias cp='nocorrect cp'
  alias man='nocorrect man'
  alias mkdir='nocorrect mkdir'
  alias mv='nocorrect mv'
  alias sudo='nocorrect sudo'
  alias su='nocorrect su'
  setopt correct_all
fi

# --- completion zstyles (native; replaces omz lib/completion.zsh) ---
zmodload -i zsh/complist
WORDCHARS=''
unsetopt menu_complete flowcontrol
setopt auto_menu complete_in_word always_to_end
bindkey -M menuselect '^o' accept-and-infer-next-history
zstyle ':completion:*:*:*:*:*' menu select
zstyle ':completion:*' matcher-list 'm:{[:lower:][:upper:]}={[:upper:][:lower:]}' 'r:|=*' 'l:|=* r:|=*'
zstyle ':completion:*' special-dirs true
zstyle ':completion:*:*:kill:*:processes' list-colors '=(#b) #([0-9]#) ([0-9a-z-]#)*=01;34=0=01'
zstyle ':completion:*:*:*:*:processes' command "ps -u $USERNAME -o pid,user,comm -w -w"
zstyle ':completion:*:cd:*' tag-order local-directories directory-stack path-directories
zstyle ':completion:*' use-cache yes
zstyle ':completion:*' cache-path $ZSH_CACHE_DIR
zstyle ':completion:*:*:*:users' ignored-patterns \
  adm amanda apache at avahi avahi-autoipd beaglidx bin cacti canna \
  clamav daemon dbus distcache dnsmasq dovecot fax ftp games gdm \
  gkrellmd gopher hacluster haldaemon halt hsqldb ident junkbust kdm \
  ldap lp mail mailman mailnull man messagebus mldonkey mysql nagios \
  named netdump news nfsnobody nobody nscd ntp nut nx obsrun openvpn \
  operator pcap polkitd postfix postgres privoxy pulse pvm quagga radvd \
  rpc rpcuser rpm rtkit scard shutdown squid sshd statd svn sync tftp \
  usbmux uucp vcsa wwwrun xfs '_*'
zstyle '*' single-ignored show
autoload -U +X bashcompinit && bashcompinit
[[ -z "$LS_COLORS" ]] || zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# --- key-bindings (native; replaces omz lib/key-bindings.zsh) ---
if (( ${+terminfo[smkx]} )) && (( ${+terminfo[rmkx]} )); then
  function zle-line-init() { echoti smkx }
  function zle-line-finish() { echoti rmkx }
  zle -N zle-line-init
  zle -N zle-line-finish
fi
autoload -Uz up-line-or-beginning-search down-line-or-beginning-search
zle -N up-line-or-beginning-search
zle -N down-line-or-beginning-search
[[ -n "${terminfo[kcuu1]}" ]] && bindkey "${terminfo[kcuu1]}" up-line-or-beginning-search
[[ -n "${terminfo[kcud1]}" ]] && bindkey "${terminfo[kcud1]}" down-line-or-beginning-search
[[ -n "${terminfo[khome]}" ]] && bindkey "${terminfo[khome]}" beginning-of-line
[[ -n "${terminfo[kend]}"  ]] && bindkey "${terminfo[kend]}"  end-of-line
[[ -n "${terminfo[kdch1]}" ]] && bindkey "${terminfo[kdch1]}" delete-char
[[ -n "${terminfo[kbs]}"   ]] && bindkey "${terminfo[kbs]}"   backward-delete-char
[[ -n "${terminfo[kcbt]}"  ]] && bindkey "${terminfo[kcbt]}"  reverse-menu-complete

# bracketed paste (native safe-paste)
autoload -Uz bracketed-paste-magic
zle -N bracketed-paste bracketed-paste-magic

# --- command-not-found (native; Ubuntu) ---
function command_not_found_handler {
  if [[ -x /usr/lib/command-not-found ]]; then
    /usr/lib/command-not-found -- "$1"
    return $?
  fi
  return 127
}

# --- terminal title (native; replaces omz lib/termsupport.zsh) ---
autoload -Uz add-zsh-hook
function set-window-title {
  case "$TERM" in
    cygwin|xterm*|putty*|rxvt*|konsole*|ansi|mlterm*|alacritty*|st*|foot*|contour*|wezterm*)
      print -Pn "\e]2;${2:q}\a"; print -Pn "\e]1;${1:q}\a" ;;
    screen*|tmux*) print -Pn "\ek${1:q}\e\\" ;;
    *) print -Pn "\e]0;${1:q}\a" ;;
  esac
}
function precmd-title { set-window-title '%15<..<%~%<<' '%n@%m:%~' }
function preexec-title { set-window-title '%n@%m:%~' "$1" }
add-zsh-hook precmd precmd-title
add-zsh-hook preexec preexec-title

# --- helpers (transcribed; sourced scripts) + autoload functions ---
for _f in $ZSH_PACK/functions/*.zsh(N); do source "$_f"; done
unset _f
autoload -Uz git_main_branch git_develop_branch

# --- history (native `history` replaces omz_history wrapper) ---
alias history='fc -l 1'
alias h=history

# --- fzf — native Debian scripts (0.44.1; fzf --zsh needs >=0.48) ---
[[ -r /usr/share/doc/fzf/examples/completion.zsh ]] && source /usr/share/doc/fzf/examples/completion.zsh
[[ -r /usr/share/doc/fzf/examples/key-bindings.zsh ]] && source /usr/share/doc/fzf/examples/key-bindings.zsh

if [[ -z "$FZF_DEFAULT_COMMAND" ]]; then
  if (( $+commands[fd] )); then
    export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
  elif (( $+commands[rg] )); then
    export FZF_DEFAULT_COMMAND='rg --files --hidden --glob "!.git/*"'
  elif (( $+commands[ag] )); then
    export FZF_DEFAULT_COMMAND='ag -l --hidden -g "" --ignore .git'
  fi
fi

# --- zoxide — native init (--cmd z gives `z`/`zi`) ---
eval "$(zoxide init --cmd z zsh)"

# --- custom layer: aliases, config (sets zsh_prompt), completions ---
source $ZSH_PACK/bootstrap.zsh

# --- prompt (promptinit; config/prompt.config sets zsh_prompt) ---
autoload -Uz promptinit && promptinit
if [[ -n "$zsh_prompt" ]]; then
  prompt "$zsh_prompt"
else
  # fallback until prompts are written (Task 5)
  PS1='%n@%m %~ %# '
fi

# --- engines: apt zsh-autosuggestions + zsh-syntax-highlighting (LAST) ---
[[ -r /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh ]] && \
  source /usr/share/zsh-autosuggestions/zsh-autosuggestions.zsh
[[ -r /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh ]] && \
  source /usr/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh
