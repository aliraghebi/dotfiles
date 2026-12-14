#!/usr/bin/env bash
APP_OS="macos,linux"
APP_BINARY="nvim"
APP_DESCRIPTION="Hyperextensible Vim-based text editor"
APP_DEPS=("brew")
APP_CONFIGS=(
  "config/nvim : ~/.config/nvim"
)
