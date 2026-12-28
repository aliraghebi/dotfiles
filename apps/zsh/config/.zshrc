# .zshrc — interactive shell configuration

# Path deduplication
typeset -U path

# Locale
export LANG="en_US.UTF-8"
export LANGUAGE="en_US.UTF-8"
export LC_ALL="en_US.UTF-8"

# Editor / terminal
EDITOR="$(command -v nvim)"
export EDITOR
SUDO_EDITOR="$(command -v nvim)"
export SUDO_EDITOR
TERM=xterm-256color
export TERM

# Homebrew — .zprofile is not tracked, so a fresh machine would have no brew on PATH
for _brew in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
  [[ -x "$_brew" ]] && { eval "$("$_brew" shellenv)"; break; }
done
unset _brew

# PATH additions
[[ -d "$HOME/bin" ]] && path+=("$HOME/bin")
[[ -d "$HOME/.local/bin" ]] && path+=("$HOME/.local/bin")
[[ -d "$HOME/.cargo/bin" ]] && path+=("$HOME/.cargo/bin")

# Oh My Zsh
export ZSH="${ZSH:-$HOME/.oh-my-zsh}"
DISABLE_AUTO_TITLE='true'

ZSH_THEME="gnzh"

plugins=(
  git
  brew
  macos
  colored-man-pages
  golang
  laravel
  composer
  npm
  docker
  docker-compose
  kubectl
  gh
  copypath
  zsh-autosuggestions
  zsh-history-substring-search
  zsh-syntax-highlighting   # must be last
)
[[ -f "$ZSH/oh-my-zsh.sh" ]] && source "$ZSH/oh-my-zsh.sh"

# Python
export VIRTUALENV_SYSTEM_SITE_PACKAGES=true

if command -v pyenv >/dev/null 2>&1 && [[ -z "$VIRTUAL_ENV" ]]; then
  export PYENV_ROOT="$HOME/.pyenv"
  path=("$PYENV_ROOT/bin" "${path[@]}")
  eval "$(pyenv init -)"
fi

# mise — activate last so it wins for the tools it manages, and stays out of the
# way for the ones it does not. Inert until a project declares them.
if command -v mise >/dev/null 2>&1; then
  eval "$(mise activate zsh)"
fi

# Cloud / Kubernetes
export AWS_VAULT_BACKEND=file

# Merge every cluster we know about — container runtimes write their context to ~/.kube/config,
# which a bare KUBECONFIG pointing at k3s.yaml would hide.
[[ -f "$HOME/.kube/config" ]] && KUBECONFIG="$HOME/.kube/config"
[[ -f "$HOME/.kube/k3s.yaml" ]] && KUBECONFIG="${KUBECONFIG:+$KUBECONFIG:}$HOME/.kube/k3s.yaml"
[[ -n "$KUBECONFIG" ]] && export KUBECONFIG

if command -v k9s >/dev/null 2>&1; then
  export K9S_CONFIG_DIR="$HOME/.config/k9s"
fi

# History
HISTFILE="$HOME/.zsh_history"
HISTSIZE=100000
SAVEHIST=100000
setopt INC_APPEND_HISTORY
setopt SHARE_HISTORY
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_IGNORE_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_FIND_NO_DUPS
setopt HIST_SAVE_NO_DUPS
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY

bindkey '\e[A' history-substring-search-up
bindkey '\e[B' history-substring-search-down

# Completion
autoload -Uz compinit && compinit -d "$XDG_CACHE_HOME/zsh/zcompdump"
zstyle ':completion:*' menu select

# Navigation
setopt AUTO_CD
setopt AUTO_PUSHD
setopt PUSHD_IGNORE_DUPS

# Aliases
if [[ "$(uname -s)" == "Darwin" ]]; then
  alias ls='ls -G'
  # Git SSH signing runs ssh-keygen, which ignores UseKeychain/AddKeysToAgent,
  # so keys must already be in the agent. Loads keys stored with
  # `ssh-add --apple-use-keychain`; the agent starts empty after each reboot.
  ssh-add -l >/dev/null 2>&1 || ssh-add --apple-load-keychain -q 2>/dev/null
else
  alias ls='ls --color=auto'
fi

alias ll='ls -lAh'
alias la='ls -A'
alias ..='cd ..'
alias ...='cd ../..'
alias grep='grep --color=auto'
alias vim='nvim'
alias vi='nvim'

# Local overrides (not tracked in dotfiles)
[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"

# bun completions
[ -s "$HOME/.bun/_bun" ] && source "$HOME/.bun/_bun"

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

export PATH="$HOME/Library/Android/sdk/platform-tools:$PATH"

# Added by Kiri: its docker and kiri commands (kiri setup --uninstall removes this)
case ":$PATH:" in *":$HOME/.kiri/bin:"*) ;; *) export PATH="$PATH:$HOME/.kiri/bin" ;; esac


arvan() {
  local key
  key="$(security find-generic-password -a "$USER" -s arvan-infra -w)" || return 1
  TF_VAR_arvan_api_key="$key" "$@"
}


hetzner() {
  local key
  key="$(security find-generic-password -a "$USER" -s hetzner-infra -w)" || return 1
  HCLOUD_TOKEN="$key" "$@"
}

