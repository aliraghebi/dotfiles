#!/usr/bin/env bash

install_brew() {
  # The formula declares a hard Xcode requirement; Command Line Tools are not enough.
  if ! xcodebuild -version >/dev/null 2>&1; then
    error "swiftlint needs full Xcode (App Store), selected via: sudo xcode-select -s /Applications/Xcode.app"
    return 1
  fi
  require_brew swiftlint
}
