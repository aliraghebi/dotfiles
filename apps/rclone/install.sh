#!/usr/bin/env bash

install_brew() {
  require_brew rclone
}

install_pacman() {
  require_pacman rclone
}

install_apt() {
  require_apt rclone
}
