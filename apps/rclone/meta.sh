#!/usr/bin/env bash
APP_OS="macos,linux"
APP_BINARY="rclone"
APP_DESCRIPTION="rclone — sync files to and from cloud storage"
APP_DEPS=("brew")
# rclone.conf holds remote credentials and OAuth tokens — never link it here.
APP_CONFIGS=()
