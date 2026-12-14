#!/usr/bin/env bash
APP_OS="macos"
APP_BINARY="glab"
APP_DESCRIPTION="GitLab CLI"
APP_DEPS=("brew")
# config.yml holds the auth token — only the aliases file is linked.
APP_CONFIGS=(
  "config/aliases.yml : ~/.config/glab-cli/aliases.yml"
)
