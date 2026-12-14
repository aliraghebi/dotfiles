#!/usr/bin/env bash
APP_OS="macos,linux"
APP_BINARY="k9s"
APP_DESCRIPTION="Kubernetes CLI dashboard"
APP_DEPS=("brew")
APP_CONFIGS=(
  "config/k9s : ~/.config/k9s"
)
