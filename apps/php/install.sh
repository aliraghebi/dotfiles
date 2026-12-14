#!/usr/bin/env bash
set -euo pipefail

# Pinned: phpredis does not build on newer PHP releases yet (8.6 fails).
_PHP_VERSION="8.5"

# Extensions Laravel needs that php-cli does not ship (ctype, fileinfo, openssl,
# pdo, tokenizer, session come with php-common), plus pgsql/redis/gd for the usual stack.
_PHP_APT_EXTENSIONS=(mbstring xml curl zip bcmath intl gd pgsql sqlite3 redis)

# Homebrew's php bundles every required extension plus pgsql, gd, intl, zip
# and bcmath. Only redis is missing, and it comes from PECL. The versioned
# formula is keg-only and conflicts with the unversioned `php` keg, so the
# latter is unlinked before the pinned one takes over.
install_brew() {
  require_brew "php@$_PHP_VERSION"
  if brew list --formula php >/dev/null 2>&1; then
    warn "Unlinking unversioned php; 'brew uninstall php' removes it"
    brew unlink php
  fi
  brew link --force --overwrite "php@$_PHP_VERSION"
  if php -m | grep -qx redis; then
    ! pkg_upgrading || pecl upgrade redis
  else
    info "Installing redis extension via PECL"
    pecl install redis </dev/null
  fi
}

install_pacman() {
  require_pacman php
}

# Ubuntu's own repos lag behind; the ondrej PPA carries every supported version.
install_apt() {
  if [[ "$(linux_distro)" != "ubuntu" ]]; then
    error "Pinned PHP $_PHP_VERSION needs the ondrej PPA, which is Ubuntu-only"
    return 1
  fi

  if ! grep -rqs 'ondrej/php' /etc/apt/sources.list.d; then
    info "Adding ondrej/php PPA"
    require_apt software-properties-common
    sudo add-apt-repository -y ppa:ondrej/php
    local f
    for f in /etc/apt/sources.list.d/ondrej-ubuntu-php-*; do
      [[ -e "$f" ]] && pkg_record root_path "$f"
    done
    sudo apt-get update -y
  fi
  _php_require_apt_all
}

_php_require_apt_all() {
  local ext
  require_apt "php${_PHP_VERSION}-cli"
  for ext in "${_PHP_APT_EXTENSIONS[@]}"; do
    require_apt "php${_PHP_VERSION}-$ext"
  done
}
