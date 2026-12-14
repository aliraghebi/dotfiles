#!/usr/bin/env bash
APP_OS="macos"
APP_BINARY="ghostty"
APP_DESCRIPTION="Fast, native GPU-accelerated terminal emulator"
APP_DEPS=("brew")
APP_CONFIGS=(
  "config/ghostty : ~/.config/ghostty"
)
