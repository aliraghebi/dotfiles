#!/usr/bin/env bash
APP_OS="macos,linux"
APP_BINARY="btop"
APP_DESCRIPTION="Resource monitor — CPU, memory, disks, network, processes"
APP_DEPS=("brew")
APP_CONFIGS=(
  "config/btop : ~/.config/btop"
)
