# Transcribed from oh-my-zsh plugins/gitignore/gitignore.plugin.zsh on 2026-12-30 (curated; see ~/.opencode/plan/2026-12-30-zsh-l3-audit.md)
#
function gi() { curl -fLw '\n' https://www.toptal.com/developers/gitignore/api/"${(j:,:)@}" }

_gitignoreio_get_command_list() {
  curl -sfL https://www.toptal.com/developers/gitignore/api/list | tr "," "\n"
}

_gitignoreio () {
  compset -P '*,'
  compadd -S '' `_gitignoreio_get_command_list`
}

compdef _gitignoreio gi
