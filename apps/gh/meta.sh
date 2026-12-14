#!/usr/bin/env bash
APP_OS="macos"
APP_BINARY="gh"
APP_DESCRIPTION="GitHub CLI"
APP_DEPS=("brew")
# hosts.yml holds the auth token — never linked.
APP_CONFIGS=(
  "config/config.yml : ~/.config/gh/config.yml"
)
