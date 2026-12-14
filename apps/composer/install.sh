#!/usr/bin/env bash
set -euo pipefail

# The brew formula hard-depends on the unversioned `php`, which would pull a
# newer PHP over the pinned one from apps/php. The official phar avoids that
# and is the same on every OS.
install() {
  local bin="$HOME/.local/bin/composer"
  if [[ -x "$bin" ]] && ! pkg_upgrading; then
    info "composer already installed"
  else
    ensure_dir "$HOME/.local/bin"
    download_file "https://getcomposer.org/download/latest-stable/composer.phar" "$bin"
    chmod +x "$bin"
  fi
  pkg_record path "$bin"
}
