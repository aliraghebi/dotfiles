#!/usr/bin/env bash

install_brew() {
  require_brew ansible
  require_brew ansible-lint
}

install_pacman() {
  require_pacman ansible
  require_pacman ansible-lint
}

install_apt() {
  require_apt ansible
  require_apt ansible-lint
}
