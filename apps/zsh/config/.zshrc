# .zshrc — interactive shell configuration

# Path deduplication
typeset -U path

# Locale
export LANG="en_US.UTF-8"
export LANGUAGE="en_US.UTF-8"
export LC_ALL="en_US.UTF-8"

# Homebrew — .zprofile is not tracked, so a fresh machine would have no brew on PATH
for _brew in /opt/homebrew/bin/brew /usr/local/bin/brew /home/linuxbrew/.linuxbrew/bin/brew; do
  [[ -x "$_brew" ]] && { eval "$("$_brew" shellenv)"; break; }
done
unset _brew

# Editor / terminal — after Homebrew, which provides nvim. .zshenv sets the
# plain-name default, so a missing nvim must not blank it.
if command -v nvim >/dev/null 2>&1; then
  EDITOR="$(command -v nvim)"
  export EDITOR SUDO_EDITOR="$EDITOR"
fi
export TERM=xterm-256color

# PATH additions
[[ -d "$HOME/bin" ]] && path+=("$HOME/bin")
[[ -d "$HOME/.local/bin" ]] && path+=("$HOME/.local/bin")
[[ -d "$HOME/.cargo/bin" ]] && path+=("$HOME/.cargo/bin")

# Oh My Zsh
export ZSH="${ZSH:-$HOME/.oh-my-zsh}"
DISABLE_AUTO_TITLE='true'

# oh-my-zsh runs compinit itself; running it again here would double its cost
ZSH_COMPDUMP="$XDG_CACHE_HOME/zsh/zcompdump"
[[ -d "$XDG_CACHE_HOME/zsh" ]] || mkdir -p "$XDG_CACHE_HOME/zsh"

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
  fzf
  fzf-tab                   # after fzf (both bind Tab), before widget-wrapping plugins
  zsh-autosuggestions
  zsh-history-substring-search
  zsh-syntax-highlighting   # must be last
)
[[ -f "$ZSH/oh-my-zsh.sh" ]] && source "$ZSH/oh-my-zsh.sh"

# Python
export VIRTUALENV_SYSTEM_SITE_PACKAGES=true
export PYTHONWARNINGS="ignore:DSA is deprecated:UserWarning"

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
setopt SHARE_HISTORY
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_FIND_NO_DUPS
setopt HIST_SAVE_NO_DUPS
setopt HIST_REDUCE_BLANKS
setopt HIST_VERIFY

bindkey '\e[A' history-substring-search-up
bindkey '\e[B' history-substring-search-down

# Completion
# fzf-tab replaces the built-in menu; the pattern matches oh-my-zsh's to override it
zstyle ':completion:*:*:*:*:*' menu no
zstyle ':completion:*' menu no
# oh-my-zsh's matchers plus a fuzzy fallback, so `ssh mgm1` finds mgmt-1
zstyle ':completion:*' matcher-list 'm:{[:lower:][:upper:]}={[:upper:][:lower:]}' 'r:|=*' 'l:|=* r:|=*' 'r:|?=**'

# zsh only offers ~/.ssh/config hosts when nothing in known_hosts or /etc/hosts
# matches, which hides them from the picker — feed it one merged list instead
_ssh_known_names() {
  awk '
    { sub(/#.*/, "") }
    FILENAME == "/etc/hosts" { for (i = 2; i <= NF; i++) print $i; next }
    FILENAME ~ /known_hosts$/ {
      if ($1 ~ /^[|@]/) next
      n = split($1, h, ",")
      for (i = 1; i <= n; i++) {
        gsub(/^\[|\]:[0-9]+$/, "", h[i])
        if (h[i] !~ /^[0-9.]+$|[:*?]/) print h[i]
      }
      next
    }
    tolower($1) == "host" { for (i = 2; i <= NF; i++) if ($i !~ /[*?!%]/) print $i }
  ' /etc/hosts "$HOME"/.ssh/known_hosts(N) "$HOME"/.ssh/config(N) "$HOME"/.ssh/config.d/*(N)
}
zstyle -e ':completion:*:hosts' hosts 'reply=(${(fu)"$(_ssh_known_names)"})'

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

export SOPS_AGE_KEY_CMD='security find-generic-password -s sops-age -w'

# Bitwarden SSH agent — only when its socket exists, else keep the system agent
if [[ -S "$HOME/.bitwarden-ssh-agent.sock" ]]; then
  export SSH_AUTH_SOCK="$HOME/.bitwarden-ssh-agent.sock"
fi
