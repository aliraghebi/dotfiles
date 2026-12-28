#!/usr/bin/env bash
APP_OS="macos,linux"
APP_BINARY="tofu"
APP_DESCRIPTION="OpenTofu — open-source infrastructure as code"
APP_DEPS=("brew")
# ~/.terraform.d and credentials.tfrc.json hold registry tokens — never link them here.
APP_CONFIGS=()
