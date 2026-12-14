#!/usr/bin/env bash

install_brew() {
  # Fully qualified so brew taps libracoder/kiri on a fresh machine
  require_brew_cask libracoder/kiri/kiri

  # Both products manage /var/run/docker.sock; whichever starts last wins.
  if brew_cask_installed docker; then
    warn "Docker Desktop is also installed — quit it before using Kiri"
  fi
}
