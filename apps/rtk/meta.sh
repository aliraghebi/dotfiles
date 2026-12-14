#!/usr/bin/env bash
APP_OS="macos"
APP_BINARY="rtk"
APP_DESCRIPTION="RTK — token-optimizing CLI proxy for LLM dev workflows"
APP_DEPS=("brew")
APP_CONFIGS=(
  "config/config.toml : ~/Library/Application Support/rtk/config.toml"
)
