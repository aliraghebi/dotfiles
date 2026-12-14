#!/usr/bin/env bash
APP_OS="macos,linux"
APP_BINARY="zsh"
APP_DESCRIPTION="Z shell"
APP_DEPS=("brew")
APP_CONFIGS=(
  "config/.zshrc : ~/.zshrc"
  "config/.zshenv : ~/.zshenv"
)
