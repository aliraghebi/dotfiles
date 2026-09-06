#!/usr/bin/env bash

install_brew() {
  require_brew ansible
}

install_pacman() {
  require_pacman ansible
}

install_apt() {
  require_apt ansible
}
