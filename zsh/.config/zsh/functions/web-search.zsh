# native web_search (replaces oh-my-zsh web-search plugin on 2026-12-30)
# minimal engine set; `grok` was the only used alias (2×)
function web_search() {
  emulate -L zsh
  local engine="$1"; shift
  local -A urls=(
    google    "https://www.google.com/search?q="
    bing      "https://www.bing.com/search?q="
    ddg       "https://www.duckduckgo.com/?q="
    chatgpt   "https://chatgpt.com/?q="
    claudeai  "https://claude.ai/new?q="
    grok      "https://grok.com/?q="
  )
  if [[ -z "$urls[$engine]" ]]; then
    print -u2 "web_search: unknown engine '$engine'"
    return 1
  fi
  local query="${*// /+}"
  if (( $+commands[xdg-open] )); then
    xdg-open "${urls[$engine]}${query}" &>/dev/null
  elif (( $+commands[open] )); then
    open "${urls[$engine]}${query}"
  else
    print -u2 "web_search: no browser opener found"
    return 1
  fi
}
alias grok='web_search grok'
