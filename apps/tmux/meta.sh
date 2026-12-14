#!/usr/bin/env bash
APP_OS="macos,linux"
APP_BINARY="tmux"
APP_DESCRIPTION="Terminal multiplexer"
APP_DEPS=("brew")
APP_CONFIGS=(
  "config/tmux.conf : ~/.config/tmux/tmux.conf"
)
